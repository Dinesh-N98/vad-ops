import "server-only";

import { getVerifiedUser } from "@/lib/auth/session";
import { getPrismaClient } from "@/lib/db";

export interface OperationalTask {
  readonly taskKey: string;
  readonly contractorId: string;
}

export interface UserContractorTaskPermission {
  readonly userId: string;
  readonly contractorId: string;
  readonly taskKey: string;
  readonly canView: boolean;
  readonly canCreate: boolean;
  readonly canEdit: boolean;
  readonly canApprove: boolean;
  readonly canExport: boolean;
}

export type AuthorizationDenialReason =
  | "MISSING_IDENTITY"
  | "MISSING_OR_REVOKED_IDENTITY"
  | "MISSING_CONTRACTOR_SCOPE"
  | "MISSING_TASK_KEY"
  | "MISSING_POLICY_DECISION"
  | "POLICY_DENIED"
  | "POLICY_NOT_IMPLEMENTED";

export type AuthorizationResult =
  | { readonly allowed: true }
  | {
      readonly allowed: false;
      readonly reason: AuthorizationDenialReason;
    };

export interface OperationalTaskAuthorizationInput {
  readonly actorId?: string | null;
  readonly contractorId?: string | null;
  readonly taskKey?: string | null;
  readonly task?: OperationalTask | null;
  readonly permission?: UserContractorTaskPermission | null;
  readonly policyDecision?: boolean | null;
}

export type PermissionAction =
  | "VIEW"
  | "CREATE"
  | "EDIT"
  | "APPROVE"
  | "EXPORT";

export interface PureAuthorizationUser {
  readonly id: string;
  readonly role: "ADMIN" | "STAFF";
  readonly isActive: boolean;
  readonly tokenVersion: number;
}

export interface TaskPermissionRow {
  readonly canView: boolean;
  readonly canCreate: boolean;
  readonly canEdit: boolean;
  readonly canApprove: boolean;
  readonly canExport: boolean;
}

export interface EvaluateTaskAuthorizationInput {
  readonly user: PureAuthorizationUser | null;
  readonly sessionTokenVersion?: number | null;
  readonly mainContractorId?: string | null;
  readonly contractorStatus?: "ACTIVE" | "INACTIVE" | null;
  readonly taskCode?: string | null;
  readonly taskIsActive?: boolean | null;
  readonly permission?: TaskPermissionRow | null;
  readonly action: PermissionAction;
}

export interface AuthorizeCurrentUserForTaskInput {
  readonly mainContractorId: string | null | undefined;
  readonly taskCode: string | null | undefined;
  readonly action: PermissionAction;
}

export type CurrentUserTaskAuthorizationResult =
  | { readonly allowed: true }
  | {
      readonly allowed: false;
      readonly reason:
        | "MISSING_OR_REVOKED_IDENTITY"
        | "MISSING_CONTRACTOR_SCOPE"
        | "MISSING_TASK_KEY"
        | "POLICY_DENIED";
    };

export function evaluateTaskAuthorization(
  input: EvaluateTaskAuthorizationInput,
): AuthorizationResult {
  if (!input.user || !input.user.isActive) {
    return { allowed: false, reason: "MISSING_OR_REVOKED_IDENTITY" };
  }
  if (
    input.sessionTokenVersion !== undefined &&
    input.sessionTokenVersion !== null &&
    input.sessionTokenVersion !== input.user.tokenVersion
  ) {
    return { allowed: false, reason: "MISSING_OR_REVOKED_IDENTITY" };
  }
  if (!input.mainContractorId) {
    return { allowed: false, reason: "MISSING_CONTRACTOR_SCOPE" };
  }
  if (!input.taskCode) {
    return { allowed: false, reason: "MISSING_TASK_KEY" };
  }
  if (input.taskIsActive !== true) {
    return { allowed: false, reason: "POLICY_DENIED" };
  }
  if (input.user.role === "ADMIN") {
    return { allowed: true };
  }
  if (input.contractorStatus !== "ACTIVE" || !input.permission) {
    return { allowed: false, reason: "POLICY_DENIED" };
  }

  const flagByAction: Record<PermissionAction, keyof TaskPermissionRow> = {
    VIEW: "canView",
    CREATE: "canCreate",
    EDIT: "canEdit",
    APPROVE: "canApprove",
    EXPORT: "canExport",
  };
  return input.permission[flagByAction[input.action]] === true
    ? { allowed: true }
    : { allowed: false, reason: "POLICY_DENIED" };
}

export async function authorizeCurrentUserForTask(
  input: AuthorizeCurrentUserForTaskInput,
): Promise<CurrentUserTaskAuthorizationResult> {
  const user = await getVerifiedUser();
  if (!user) {
    return { allowed: false, reason: "MISSING_OR_REVOKED_IDENTITY" };
  }
  if (!input.mainContractorId) {
    return { allowed: false, reason: "MISSING_CONTRACTOR_SCOPE" };
  }
  if (!input.taskCode) {
    return { allowed: false, reason: "MISSING_TASK_KEY" };
  }

  try {
    const prisma = getPrismaClient();
    const [contractor, task] = await Promise.all([
      prisma.mainContractor.findUnique({
        where: { id: input.mainContractorId },
        select: { id: true, status: true },
      }),
      prisma.operationalTask.findUnique({
        where: { code: input.taskCode },
        select: { id: true, code: true, isActive: true },
      }),
    ]);

    if (!contractor || !task || !task.isActive) {
      return { allowed: false, reason: "POLICY_DENIED" };
    }
    if (user.role === "ADMIN") {
      return { allowed: true };
    }
    if (contractor.status !== "ACTIVE") {
      return { allowed: false, reason: "POLICY_DENIED" };
    }

    const permission = await prisma.userContractorTaskPermission.findUnique({
      where: {
        userId_mainContractorId_operationalTaskId: {
          userId: user.id,
          mainContractorId: contractor.id,
          operationalTaskId: task.id,
        },
      },
      select: {
        canView: true,
        canCreate: true,
        canEdit: true,
        canApprove: true,
        canExport: true,
      },
    });

    const result = evaluateTaskAuthorization({
      user: {
        id: user.id,
        role: user.role,
        isActive: user.isActive,
        tokenVersion: user.tokenVersion,
      },
      sessionTokenVersion: user.tokenVersion,
      mainContractorId: contractor.id,
      contractorStatus: contractor.status,
      taskCode: task.code,
      taskIsActive: task.isActive,
      permission,
      action: input.action,
    });

    if (!result.allowed) {
      return {
        allowed: false,
        reason:
          result.reason === "MISSING_OR_REVOKED_IDENTITY" ||
          result.reason === "MISSING_CONTRACTOR_SCOPE" ||
          result.reason === "MISSING_TASK_KEY"
            ? result.reason
            : "POLICY_DENIED",
      };
    }
    return { allowed: true };
  } catch {
    return { allowed: false, reason: "POLICY_DENIED" };
  }
}

export function authorizeOperationalTask(
  input: OperationalTaskAuthorizationInput,
): AuthorizationResult {
  if (!input.actorId) {
    return { allowed: false, reason: "MISSING_IDENTITY" };
  }
  if (!input.contractorId) {
    return { allowed: false, reason: "MISSING_CONTRACTOR_SCOPE" };
  }
  if (!input.taskKey) {
    return { allowed: false, reason: "MISSING_TASK_KEY" };
  }
  if (input.policyDecision === null || input.policyDecision === undefined) {
    return { allowed: false, reason: "MISSING_POLICY_DECISION" };
  }
  if (!input.policyDecision) {
    return { allowed: false, reason: "POLICY_DENIED" };
  }
  return { allowed: false, reason: "POLICY_NOT_IMPLEMENTED" };
}

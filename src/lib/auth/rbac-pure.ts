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

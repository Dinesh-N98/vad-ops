import "server-only";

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

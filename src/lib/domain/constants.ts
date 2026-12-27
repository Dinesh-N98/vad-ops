export const SITE_STATUS_DATABASE_VALUES = [
  "NEW",
  "ONGOING",
  "PAUSED",
  "DONE",
] as const;

export type SiteStatusDatabaseValue =
  (typeof SITE_STATUS_DATABASE_VALUES)[number];

export const SITE_STATUS_LABELS: Record<SiteStatusDatabaseValue, string> = {
  NEW: "New",
  ONGOING: "Ongoing",
  PAUSED: "Paused",
  DONE: "Done",
};

export type SiteStatus = (typeof SITE_STATUS_LABELS)[SiteStatusDatabaseValue];

export const LABOR_RANK_DATABASE_VALUES = ["SKILLED", "UNSKILLED"] as const;

export type LaborRankDatabaseValue =
  (typeof LABOR_RANK_DATABASE_VALUES)[number];

export const LABOR_RANK_LABELS: Record<LaborRankDatabaseValue, string> = {
  SKILLED: "Skilled",
  UNSKILLED: "Unskilled",
};

export type LaborRank =
  (typeof LABOR_RANK_LABELS)[LaborRankDatabaseValue];

export const PERSON_STATUS_DATABASE_VALUES = ["ACTIVE", "INACTIVE"] as const;

export type PersonStatusDatabaseValue =
  (typeof PERSON_STATUS_DATABASE_VALUES)[number];

export const PERSON_STATUS_LABELS: Record<
  PersonStatusDatabaseValue,
  string
> = {
  ACTIVE: "Active",
  INACTIVE: "Inactive",
};

export type PersonStatus =
  (typeof PERSON_STATUS_LABELS)[PersonStatusDatabaseValue];

export const EFFECTIVE_DATED_RATE_TYPES = {
  SUPPLY_OVERHEAD: "SUPPLY_OVERHEAD",
  SUBCONTRACTOR_COMMISSION: "SUBCONTRACTOR_COMMISSION",
} as const;

export type EffectiveDatedRateType =
  (typeof EFFECTIVE_DATED_RATE_TYPES)[keyof typeof EFFECTIVE_DATED_RATE_TYPES];

export const OPERATIONAL_TASK_CODES = {
  DASHBOARD_VIEW: "DASHBOARD_VIEW",
  MAIN_CONTRACTOR_MANAGE: "MAIN_CONTRACTOR_MANAGE",
  USER_MANAGE: "USER_MANAGE",
  PERMISSION_MANAGE: "PERMISSION_MANAGE",
  AUDIT_LOG_VIEW: "AUDIT_LOG_VIEW",
} as const;

export type OperationalTaskCode =
  (typeof OPERATIONAL_TASK_CODES)[keyof typeof OPERATIONAL_TASK_CODES];

export const PERSON_TYPE_VALUES = ["LABOR", "OFFICE_STAFF"] as const;
export type PersonType = (typeof PERSON_TYPE_VALUES)[number];

export const RANK_CHANGE_TYPE_VALUES = ["INITIAL", "PROMOTE", "DEMOTE"] as const;
export type RankChangeType = (typeof RANK_CHANGE_TYPE_VALUES)[number];

export const DEDUCTION_CALC_MODE_VALUES = [
  "FIXED_AMOUNT",
  "RATE_RATIO",
  "MANUAL_ENTRY",
] as const;
export type DeductionCalcMode =
  (typeof DEDUCTION_CALC_MODE_VALUES)[number];

export const CASH_ENTRY_DIRECTION_VALUES = ["INFLOW", "OUTFLOW"] as const;
export type CashEntryDirection =
  (typeof CASH_ENTRY_DIRECTION_VALUES)[number];

export const CASH_ENTRY_TYPE_VALUES = [
  "CASH_RECEIVED",
  "SITE_ADVANCE",
  "FOOD_ALLOWANCE",
  "SITE_EXPENSE",
  "SUBCONTRACTOR_BILL_PAYMENT",
  "OFFICE_EXPENSE",
  "CUSTODIAN_TRANSFER_OUT",
  "CUSTODIAN_TRANSFER_IN",
  "ONLINE_TRANSFER",
  "OTHER_OUTFLOW",
] as const;
export type CashEntryType = (typeof CASH_ENTRY_TYPE_VALUES)[number];

export const PAYMENT_METHOD_VALUES = [
  "CASH",
  "ONLINE_TRANSFER",
  "BANK_TRANSFER",
  "CHEQUE",
] as const;
export type PaymentMethod = (typeof PAYMENT_METHOD_VALUES)[number];

export const TRANSACTION_STATUS_VALUES = ["RECORDED", "VOIDED"] as const;
export type TransactionStatus =
  (typeof TRANSACTION_STATUS_VALUES)[number];

export const SITE_EXPENSE_CATEGORY_VALUES = [
  "GENERAL_SITE_EXPENSE",
  "SUPERVISOR_ALLOWANCE",
  "TRANSPORT",
  "TOOLS_CONSUMABLES",
  "OFFICE_OVERHEAD",
  "UTILITIES",
  "OTHER",
] as const;
export type SiteExpenseCategory =
  (typeof SITE_EXPENSE_CATEGORY_VALUES)[number];

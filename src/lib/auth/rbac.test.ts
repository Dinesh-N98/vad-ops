import "node:test";

import assert from "node:assert/strict";
import { test } from "node:test";
import { evaluateTaskAuthorization } from "./rbac-pure";

const staff = {
  id: "user-test",
  role: "STAFF" as const,
  isActive: true,
  tokenVersion: 3,
};
const admin = {
  id: "admin-test",
  role: "ADMIN" as const,
  isActive: true,
  tokenVersion: 1,
};
const permission = {
  canView: true,
  canCreate: false,
  canEdit: true,
  canApprove: false,
  canExport: false,
};

test("missing identity is denied", () => {
  assert.equal(evaluateTaskAuthorization({
    user: null,
    mainContractorId: "contractor-test",
    taskCode: "DASHBOARD_VIEW",
    taskIsActive: true,
    permission,
    action: "VIEW",
  }).allowed, false);
});

test("inactive user and token mismatch are denied", () => {
  assert.equal(evaluateTaskAuthorization({
    user: { ...staff, isActive: false },
    sessionTokenVersion: 3,
    mainContractorId: "contractor-test",
    taskCode: "DASHBOARD_VIEW",
    taskIsActive: true,
    permission,
    action: "VIEW",
  }).allowed, false);
  assert.equal(evaluateTaskAuthorization({
    user: staff,
    sessionTokenVersion: 2,
    mainContractorId: "contractor-test",
    taskCode: "DASHBOARD_VIEW",
    taskIsActive: true,
    permission,
    action: "VIEW",
  }).allowed, false);
});

test("missing contractor scope, task, and inactive task are denied", () => {
  assert.equal(evaluateTaskAuthorization({
    user: staff,
    mainContractorId: null,
    taskCode: "DASHBOARD_VIEW",
    taskIsActive: true,
    permission,
    action: "VIEW",
  }).allowed, false);
  assert.equal(evaluateTaskAuthorization({
    user: staff,
    mainContractorId: "contractor-test",
    taskCode: null,
    taskIsActive: true,
    permission,
    action: "VIEW",
  }).allowed, false);
  assert.equal(evaluateTaskAuthorization({
    user: staff,
    mainContractorId: "contractor-test",
    taskCode: "DASHBOARD_VIEW",
    taskIsActive: false,
    permission,
    action: "VIEW",
  }).allowed, false);
});

test("missing permission row and false flags are denied", () => {
  assert.equal(evaluateTaskAuthorization({
    user: staff,
    mainContractorId: "contractor-test",
    contractorStatus: "ACTIVE",
    taskCode: "DASHBOARD_VIEW",
    taskIsActive: true,
    permission: null,
    action: "VIEW",
  }).allowed, false);
  assert.equal(evaluateTaskAuthorization({
    user: staff,
    mainContractorId: "contractor-test",
    contractorStatus: "ACTIVE",
    taskCode: "DASHBOARD_VIEW",
    taskIsActive: true,
    permission,
    action: "CREATE",
  }).allowed, false);
});

test("true staff flag and verified live-admin role are allowed", () => {
  assert.equal(evaluateTaskAuthorization({
    user: staff,
    mainContractorId: "contractor-test",
    contractorStatus: "ACTIVE",
    taskCode: "DASHBOARD_VIEW",
    taskIsActive: true,
    permission,
    action: "VIEW",
  }).allowed, true);
  assert.equal(evaluateTaskAuthorization({
    user: admin,
    mainContractorId: "contractor-test",
    contractorStatus: "ACTIVE",
    taskCode: "DASHBOARD_VIEW",
    taskIsActive: true,
    permission: null,
    action: "EXPORT",
  }).allowed, true);
});

test("inactive contractor is denied for staff", () => {
  assert.equal(evaluateTaskAuthorization({
    user: staff,
    mainContractorId: "contractor-test",
    contractorStatus: "INACTIVE",
    taskCode: "DASHBOARD_VIEW",
    taskIsActive: true,
    permission,
    action: "VIEW",
  }).allowed, false);
});

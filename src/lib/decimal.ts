import "server-only";

import Decimal from "decimal.js";

export type DecimalInput = Decimal | string;
export type Money = Decimal;

function toDecimal(value: DecimalInput): Decimal {
  return new Decimal(value);
}

export function addAmounts(left: DecimalInput, right: DecimalInput): Decimal {
  return toDecimal(left).plus(toDecimal(right));
}

export function subtractAmounts(
  left: DecimalInput,
  right: DecimalInput,
): Decimal {
  return toDecimal(left).minus(toDecimal(right));
}

export function multiplyAmounts(
  left: DecimalInput,
  right: DecimalInput,
): Decimal {
  return toDecimal(left).times(toDecimal(right));
}

export function divideAmounts(
  dividend: DecimalInput,
  divisor: DecimalInput,
): Decimal {
  const decimalDivisor = toDecimal(divisor);
  if (decimalDivisor.isZero()) {
    throw new RangeError("Cannot divide an amount by zero.");
  }

  return toDecimal(dividend).dividedBy(decimalDivisor);
}

export function percentageOf(
  amount: DecimalInput,
  percentage: DecimalInput,
): Decimal {
  return toDecimal(amount).times(toDecimal(percentage)).dividedBy(100);
}

export function roundCurrency(amount: DecimalInput): Decimal {
  return toDecimal(amount).toDecimalPlaces(2, Decimal.ROUND_HALF_UP);
}

export function formatLKR(amount: DecimalInput): string {
  const rounded = roundCurrency(amount).toFixed(2);
  const isNegative = rounded.startsWith("-");
  const unsigned = isNegative ? rounded.slice(1) : rounded;
  const [integerPart, fractionalPart] = unsigned.split(".");
  const groupedInteger = integerPart.replace(/\B(?=(\d{3})+(?!\d))/g, ",");

  return `LKR ${isNegative ? "-" : ""}${groupedInteger}.${fractionalPart}`;
}

public enum TransactionCodeResult {
  case issued(IssuanceResult)
  case failed(Error)
  case cancelled
}

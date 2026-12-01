import BITCore
import FactoryKit
import Foundation

@MainActor
@Observable
public final class LicencesListViewModel: ViewModel {

  // MARK: Internal

  enum State: Equatable {
    case loading
    case results([PackageDependency])
    case empty
    case error(AppErrorEvent)
  }

  private(set) var state = State.loading

  func onAppear() {
    guard state == .loading else { return }
    loadPackages()
  }

  // MARK: Private

  @ObservationIgnored @Injected(\.fetchPackagesUseCase) private var fetchPackagesUseCase

  private func loadPackages() {
    do {
      let packages = try fetchPackagesUseCase.execute()
      state = packages.isEmpty ? .empty : .results(packages)
    } catch {
      state = .error(log(error))
    }
  }
}

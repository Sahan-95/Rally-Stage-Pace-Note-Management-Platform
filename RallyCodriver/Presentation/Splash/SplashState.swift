// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation

@MainActor
final class SplashState: ObservableObject {
    @Injected private var createFolderUseCase: CreateFolderUseCaseProtocol
    @Injected private var saveSettingsUseCase: SaveSettingsUseCaseProtocol
    @Injected private var createSettingsTrashUseCase: CreateSettingsTrashUseCaseProtocol
    @Injected private var deleteTrashUseCase: DeleteTrashUseCaseProtocol

    private var navigationRouter: NavigationRouter?

    init() {}

    func onViewAppear(router: NavigationRouter) {
        navigationRouter = router
        startSetup() 
    }

    private func startSetup() {
        Task { [weak self] in
            guard let self = self else { return }

            print("🚀 Splash setup started")

            do {
                try await withThrowingTaskGroup(of: Void.self) { group in

                    group.addTask {
                        print("Step 1 START: createRootFolders")
                        await self.createFolderUseCase.createRootFolders()
                        print("Step 1 DONE")
                    }

                    group.addTask {
                        print("Step 2 START: saveDefaultSettings")
                        await self.saveSettingsUseCase.saveDefaultSettings()
                        print("Step 2 DONE")
                    }

                    group.addTask {
                        print("Step 3 START: createTrashFolder")
                        await self.createSettingsTrashUseCase.createTrashFolder()
                        print("Step 3 DONE")
                    }

                    group.addTask {
                        print("Step 4 START: cleanTrashIfNeeded")
                        await self.deleteTrashUseCase.cleanTrashIfNeeded()
                        print("Step 4 DONE")
                    }

                    for try await _ in group { }
                }
            } catch {
                print("Setup failed: \(error)")
            }

            print("Step 5: navigating to main")

            try? await Task.sleep(nanoseconds: 1_000_000_000)

            await MainActor.run {
                self.navigationRouter?.set(to: .main)
            }

            print("Splash setup completed")
        }
    }
}

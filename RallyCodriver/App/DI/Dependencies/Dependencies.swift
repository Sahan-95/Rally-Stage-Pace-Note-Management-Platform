// Copyright ©2023 Rally Solutions. All rights reserved.

import UIKit

func injectDependencies(into container: ContainerType) {
    injectCore(into: container)
    injectMappers(into: container)
    injectServices(into: container)
    injectRepositories(into: container)
    injectDataSources(into: container)
    injectProviders(into: container)
    injectUseCases(into: container)
}

import Testing
@testable import Cachecroute

// 🎁 FOURNI — LISEZ CE FICHIER DÈS MAINTENANT : c'est votre CAHIER DES CHARGES. Il décrit très
// exactement ce que votre code doit faire, mieux que n'importe quel énoncé.
//
// ⚠️ Mais ne le COPIEZ dans `CachecrouteTests/` qu'à l'étape 7bis du sujet, quand les 4 types
//    qu'il utilise existent (`HouseCodeGenerator`, `InMemoryHouseRepository`, `CreateHouseModel`,
//    `JoinHouseModel`). Copié plus tôt, il empêche le projet de compiler — ce qui vous bloquerait.
//    (Vous pouvez aussi le copier plus tôt et commenter les `struct` pas encore concernées.)
//
// Lancer : ⌘U dans Xcode.

/// Générateur déterministe pour les tests (générateur congruentiel à graine).
/// Conforme à `RandomNumberGenerator` : c'est tout ce que `HouseCodeGenerator` exige.
///
/// PÉDAGO : voilà le bénéfice concret de l'injection d'aléa. Même graine ⇒ même suite de nombres
/// ⇒ test reproductible. C'est l'équivalent exact de `Random(42)` côté Android.
struct SeededGenerator: RandomNumberGenerator {
    private var state: UInt64
    init(seed: UInt64) { state = seed }
    mutating func next() -> UInt64 {
        state = state &* 6364136223846793005 &+ 1442695040888963407
        return state
    }
}

/// Faux repository Maison à état contrôlable, pour tester `JoinHouseModel` SANS la vraie
/// implémentation. Il suffit de respecter le protocole.
///
/// PÉDAGO : c'est LA raison d'être du protocole. On teste la logique du pavé numérique sans
/// générateur de code, sans maison de démo, sans rien. Le test choisit le code valide.
@MainActor
final class FakeHouseRepository: HouseRepository {
    private(set) var currentHouse: House?
    private let validCode: String

    init(initial: House? = nil, validCode: String = "4827") {
        self.currentHouse = initial
        self.validCode = validCode
    }

    func createHouse(name: String) async -> House {
        House(id: "fake", name: name, code: "0000")
    }

    func joinHouse(code: String) async throws -> House {
        guard code == validCode else { throw HouseError.notFound }
        let house = House(id: "fake", name: "Maison test", code: code)
        currentHouse = house
        return house
    }

    func enter(_ house: House) { currentHouse = house }
}

// MARK: - Étape 2 : le générateur de code

struct HouseCodeGeneratorTests {
    @Test func genereQuatreChiffres() {
        var gen = HouseCodeGenerator(rng: SeededGenerator(seed: 42))
        let code = gen.generate(existing: [])
        #expect(code.count == 4)
        #expect(code.allSatisfy { $0.isNumber })
    }

    @Test func deterministeAvecUneGraine() {
        var a = HouseCodeGenerator(rng: SeededGenerator(seed: 7))
        var b = HouseCodeGenerator(rng: SeededGenerator(seed: 7))
        #expect(a.generate(existing: []) == b.generate(existing: []))
    }

    @Test func eviteLesDoublons() {
        var first = HouseCodeGenerator(rng: SeededGenerator(seed: 7))
        let firstCode = first.generate(existing: [])
        var second = HouseCodeGenerator(rng: SeededGenerator(seed: 7))
        let code = second.generate(existing: [firstCode])
        #expect(code != firstCode)
        #expect(code.count == 4)
    }
}

// MARK: - Étape 3 : l'implémentation en mémoire

@MainActor
struct HouseRepositoryTests {
    private func repository() -> InMemoryHouseRepository {
        InMemoryHouseRepository(codeGenerator: HouseCodeGenerator(rng: SeededGenerator(seed: 1)))
    }

    @Test func auDepartAucuneMaisonCourante() {
        #expect(repository().currentHouse == nil)
    }

    /// LE test de la séance : créer NE rend PAS la maison courante. Seul `enter(_:)` le fait.
    @Test func creerPuisEntrerRendLaMaisonCourante() async {
        let repo = repository()
        let house = await repo.createHouse(name: "Coloc des Lilas")
        #expect(house.name == "Coloc des Lilas")
        #expect(house.code.count == 4)
        #expect(repo.currentHouse == nil)   // pas active tant qu'on n'est pas « entré »
        repo.enter(house)
        #expect(repo.currentHouse == house)
    }

    @Test func rejoindreLeCodeDeDemoFonctionne() async throws {
        let repo = repository()
        let house = try await repo.joinHouse(code: "4827")
        #expect(house.name == "Coloc des Lilas")
        #expect(repo.currentHouse == house)
    }

    @Test func rejoindreUnCodeInconnuEchoue() async {
        let repo = repository()
        do {
            _ = try await repo.joinHouse(code: "1111")
            #expect(Bool(false), "rejoindre un code inconnu devrait lever une erreur")
        } catch {
            #expect(error as? HouseError == .notFound)
        }
    }
}

// MARK: - Étape 5 : le modèle « créer »

@MainActor
struct CreateHouseModelTests {
    @Test func nomTronqueA30Caracteres() {
        let model = CreateHouseModel(repository: FakeHouseRepository())
        model.name = String(repeating: "a", count: 40)
        #expect(model.name.count == 30)
    }

    @Test func nomVideOuBlancInterditLaCreation() {
        let model = CreateHouseModel(repository: FakeHouseRepository())
        #expect(model.canCreate == false)
        model.name = "   "
        #expect(model.canCreate == false)
        model.name = "Coloc"
        #expect(model.canCreate)
    }

    @Test func creerRenvoieLaMaison() async {
        let model = CreateHouseModel(repository: FakeHouseRepository())
        model.name = "Coloc des Lilas"
        let house = await model.create()
        #expect(house?.name == "Coloc des Lilas")
    }
}

// MARK: - Étape 7 : le modèle « rejoindre »

@MainActor
struct JoinHouseModelTests {
    @Test func onDigitAjouteAuPlusQuatreChiffres() {
        let model = JoinHouseModel(repository: FakeHouseRepository())
        "48271".forEach { model.onDigit($0) }
        #expect(model.code == "4827")
    }

    @Test func onBackspaceSupprimeLeDernier() {
        let model = JoinHouseModel(repository: FakeHouseRepository())
        "48".forEach { model.onDigit($0) }
        model.onBackspace()
        #expect(model.code == "4")
    }

    @Test func codeCorrectRejoint() async {
        let repo = FakeHouseRepository(validCode: "4827")
        let model = JoinHouseModel(repository: repo)
        "4827".forEach { model.onDigit($0) }
        await model.validate()
        #expect(repo.currentHouse != nil)
        #expect(model.hasError == false)
    }

    @Test func codeInvalideDeclencheErreurEtSecousse() async {
        let model = JoinHouseModel(repository: FakeHouseRepository(validCode: "4827"))
        "0000".forEach { model.onDigit($0) }
        await model.validate()
        #expect(model.hasError)
        #expect(model.shakeTrigger == 1)
    }

    @Test func premierChiffreApresErreurEffaceLErreur() async {
        let model = JoinHouseModel(repository: FakeHouseRepository(validCode: "4827"))
        "0000".forEach { model.onDigit($0) }
        await model.validate()
        model.onDigit("1")
        #expect(model.hasError == false)
        #expect(model.code == "1")
    }
}

// MARK: - Étape 8 : la garde de navigation

/// Les deux lignes du tableau de vérité que le TP ajoute. Le reste du tableau est dans
/// `OnboardingTests.swift`.
///
/// PÉDAGO : `splashDuration: .zero` — la durée du splash est injectée, donc un test n'attend pas
/// 4 secondes. `FakeOnboardingStore` est déjà défini dans `OnboardingTests.swift` : un seul faux,
/// réutilisé par tous les tests du module.
@MainActor
struct RootModelHouseTests {
    private func loggedInService() async -> FakeAuthService {
        let service = FakeAuthService()
        _ = try? await service.signIn(email: "demo@cachecrout.app", password: "motdepasse1")
        return service
    }

    private func model(house: House?) async -> RootModel {
        RootModel(
            onboardingStore: FakeOnboardingStore(seen: true),
            authService: await loggedInService(),
            houseRepository: FakeHouseRepository(initial: house),
            splashDuration: .zero
        )
    }

    @Test func connecteSansMaisonVaVersLeChoix() async {
        #expect(await model(house: nil).startDestination == .house)
    }

    @Test func connecteAvecMaisonVaVersAccueil() async {
        let house = House(id: "lilas", name: "Coloc des Lilas", code: "4827")
        #expect(await model(house: house).startDestination == .home)
    }
}

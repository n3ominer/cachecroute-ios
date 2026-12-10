import SwiftUI

/// Écran de choix : créer ou rejoindre une maison (deux cartes héros).
///
/// 🎁 FOURNI — vous n'avez PAS à écrire cet écran. C'est l'assemblage de composants du design
/// system de la séance 1. Aujourd'hui on ne dessine pas de pixels : on code une FEATURE
/// (domaine, données, état, navigation).
///
/// PÉDAGO — remarquez la forme de l'API : la vue ne connaît NI le repository, NI la navigation.
/// Elle reçoit deux fermetures `onCreate` / `onJoin` et se contente de les appeler. C'est son
/// parent (`HouseFlowView`) qui décide ce que « créer » veut dire. Une vue « bête » comme celle-ci
/// est réutilisable et testable en `#Preview` sans aucune dépendance.
struct HouseChoiceView: View {
    let onCreate: () -> Void
    let onJoin: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            CCLargeHeader(title: "Votre maison", subtitle: "Créez votre foyer ou rejoignez celui de votre coloc.")
            VStack(spacing: Spacing.md) {
                HeroCard(
                    title: "Créer une maison",
                    subtitle: "Lancez un nouveau foyer et invitez les autres.",
                    illustration: "obj_maison",
                    container: CCColor.primaryContainer,
                    onContainer: CCColor.onPrimaryContainer,
                    action: onCreate
                )
                HeroCard(
                    title: "Rejoindre une maison",
                    subtitle: "Entrez le code d'invitation à 4 chiffres.",
                    illustration: "obj_porte",
                    container: CCColor.secondaryContainer,
                    onContainer: CCColor.onSecondaryContainer,
                    action: onJoin
                )
                Text("Vous pourrez changer de maison plus tard dans les réglages.")
                    .font(.ccBodyMedium)
                    .foregroundStyle(CCColor.onSurfaceVariant)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .padding(.top, Spacing.sm)
            }
            .padding(.horizontal, Spacing.md)
            Spacer()
        }
        .background(CCColor.background)
    }
}

/// Carte héros 232 pt, toute cliquable (bouton accessible), avec pastille chevron.
private struct HeroCard: View {
    let title: String
    let subtitle: String
    let illustration: String
    let container: Color
    let onContainer: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack(alignment: .topLeading) {
                Image(illustration)
                    .resizable().scaledToFit()
                    .frame(width: Dimens.illustrationObject, height: Dimens.illustrationObject)
                    .frame(maxWidth: .infinity, alignment: .topTrailing)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: Spacing.sm) {
                    Text(title).font(.ccHeadlineSmall).foregroundStyle(onContainer)
                    Text(subtitle).font(.ccBodyMedium).foregroundStyle(onContainer)
                        .frame(maxWidth: 200, alignment: .leading)
                }
                VStack {
                    Spacer()
                    HStack {
                        ZStack {
                            Circle().fill(onContainer).frame(width: Dimens.touchTarget, height: Dimens.touchTarget)
                            Image(systemName: "chevron.right").foregroundStyle(container)
                        }
                        Spacer()
                    }
                }
            }
            .padding(Spacing.lg)
            .frame(height: 232)
            .frame(maxWidth: .infinity)
            .background(container, in: RoundedRectangle(cornerRadius: CornerRadius.large))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
        .accessibilityHint(subtitle)
    }
}

#Preview("Choix – clair") { HouseChoiceView(onCreate: {}, onJoin: {}) }
#Preview("Choix – sombre") { HouseChoiceView(onCreate: {}, onJoin: {}).preferredColorScheme(.dark) }

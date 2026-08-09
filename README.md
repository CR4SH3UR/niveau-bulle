# Niveau à bulle 🫧

Une application de **niveau à bulle** élégante et précise pour Android et iOS, construite avec **Flutter**. Elle utilise l'accéléromètre pour mesurer l'inclinaison, le niveau et l'aplomb, avec un historique de mesures que l'on peut noter.

<p align="center">
  <img src="screenshots/level.png" width="280" alt="Écran principal" />
  <img src="screenshots/about.png" width="280" alt="Écran À propos" />
</p>

## ✨ Fonctionnalités

- **À plat** — cadran œil-de-bœuf : pose le téléphone à plat, la bulle se centre quand c'est de niveau.
- **Sur la tranche** — ligne d'horizon type clinomètre qui reste à l'horizontale du monde, avec le grand angle affiché.
- **Aplomb** — fiole verticale pour vérifier qu'un mur est bien d'aplomb.
- **Retour visuel + haptique** : passage au vert et vibration quand c'est de niveau (±0,4°).
- **Filtre passe-bas** pour une bulle fluide, sans tremblement.
- **Calibration** par mode (mise à zéro sur une surface de référence), **Figer** l'affichage.
- **Enregistrement des mesures** + historique avec **note ⭐ de 0 à 5** et étiquette personnalisée.
- **Bilingue FR / EN** avec sélecteur de langue intégré (persisté).
- Thème sombre soigné et **icône adaptative**.

## 🚀 Développement

```bash
flutter pub get
flutter run --release   # le mode release est nettement plus fluide que debug
```

Regénérer les ressources dérivées si besoin :

```bash
flutter gen-l10n                    # traductions (lib/l10n/*.arb)
dart run flutter_launcher_icons     # icônes (assets/icon/*.png)
```

## 🔏 Signature (build release)

La release est signée à partir de `android/key.properties` (non versionné), avec repli sur la clé de debug si le fichier est absent.

1. Générer un keystore (garde précieusement le mot de passe — sa perte empêche toute future mise à jour Play Store) :

   ```bash
   keytool -genkey -v -keystore niveau-bulle-upload.jks -storetype JKS -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```

2. Copier `android/key.properties.example` en `android/key.properties` et renseigner tes mots de passe et le chemin du keystore.
3. `flutter build apk --release` (ou `appbundle`) produit alors un binaire signé.

> `key.properties` et les fichiers `*.jks` / `*.keystore` sont ignorés par git — ne les partage jamais.

## 🧱 Stack

Flutter · Dart · [sensors_plus](https://pub.dev/packages/sensors_plus) · [shared_preferences](https://pub.dev/packages/shared_preferences) · [package_info_plus](https://pub.dev/packages/package_info_plus) · localisation `gen-l10n`

## 🧭 Comment ça marche

La position du téléphone est déduite de la direction de la pesanteur (accéléromètre) :

- axe **z** dominant → à plat → cadran œil-de-bœuf 2D ;
- téléphone sur la tranche → ligne d'horizon (roulis) ou fiole d'aplomb (basculement avant/arrière).

Les angles sont calculés par `atan2` sur les composantes de la pesanteur, lissées par un filtre passe-bas exponentiel.

---

*Construit avec Flutter.*

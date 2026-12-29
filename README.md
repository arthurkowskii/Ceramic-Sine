# Ceramic Sine

**Un effet vocal à trois sinus pour DAW.** Ceramic Sine analyse une source audio et reconstruit sa voix avec des sinusoïdes pures. Aucun signal original n'est mélangé à la sortie.

Inspiré de la *sine-wave speech* de Philip Rubin (Haskins Laboratories, fin des années 1970), remise au goût du jour dans une démonstration d'Andrew Huang.

## Les quatre algorithmes

| Mode | Fonctionnement |
| --- | --- |
| **Speech 1970s** | Analyse LPC et suivi de trois résonances formantiques. À essayer sur une voix parlée ou chantée. |
| **Spectral** | Suivi des 16 partiels les plus forts de la source. Fonctionne avec presque n'importe quel son. |
| **Ceramic** | Diction autonome : la tête cherche à parler en réaction à la hauteur, au niveau et à la brillance de l'entrée. |
| **Hybrid** | Comme Ceramic, avec une quatrième sinusoïde sur la fondamentale détectée pour retrouver le grave. |

## Les deux contrôles

- **Articulation** — amplitude des mouvements de fréquence et de la diction.
- **Harmonicity** — attire progressivement les sinus vers les harmoniques de la hauteur détectée.

Le curseur central **Algorithm** change de moteur. La courbe affiche les fréquences des sinus actifs et le niveau de l'entrée.

## Installation

Télécharger `Ceramic-Sine-0.1.0-Windows-Setup.exe` depuis les versions GitHub et le lancer. Fermer les logiciels audio pendant l'installation ou la mise à jour. L'installateur place le VST3 dans le dossier VST3 de l'utilisateur et ajoute une entrée dans **Applications**.

Emplacement par défaut :

```text
%LOCALAPPDATA%\Programs\Common\VST3\Ceramic Sine.vst3
```

L'installateur suit le dossier VST3 standard de l'utilisateur. Un autre dossier peut être choisi en ligne de commande avec `/VST3DIR="D:\Mon dossier VST3"`.

Dans REAPER : Options → Préférences → VST → Rescan → Chercher un nouvel effet, puis filtrer sur `Ceramic Sine`.

## Prise en main

1. Charger Ceramic Sine sur une piste.
2. Envoyer dans l'effet une voix parlée, une mélodie, une batterie ou un synthé.
3. Pour entendre immédiatement le côté « tête qui cherche à parler », essayer **Ceramic** avec Articulation à 50 % et Harmonicity à 0 %.
4. Pour retrouver une note tenue dans Hybrid, monter Harmonicity.
5. Pour la démonstration historique, choisir **Speech 1970s** et parler de près, sur des voyelles tenues.

## Limites connues

- L'analyse a lieu toutes les 10 ms et ajoute une petite latence de groupe, sans compensation automatique côté hôte. Une piste avec délai négatif ou une compensation manuelle suffit pour un enregistrement aligné.
- Speech 1970s perd les consonnes non voisées et supporte mieux les voyelles que la parole rapide. C'est aussi ce qui rend la démonstration intéressante.
- Aucun échantillon vocal n'est embarqué. Les trajectoires de Speech 1970s sont calculées à partir de l'audio reçu.

## Compiler depuis les sources

Prérequis : Windows x64, Visual Studio 2022 avec C++, CMake ≥ 3.22, Git.

```powershell
cmake -S . -B build
cmake --build build --config Release --target CeramicSine_VST3 --parallel 10
```

Le bundle est produit dans `build/CeramicSine_artefacts/Release/VST3/Ceramic Sine.vst3`.

### Installateur Windows

Installer [Inno Setup 6](https://jrsoftware.org/isinfo.php), puis :

```powershell
.\scripts\build-installer.ps1
```

Le script recompile le VST3 et génère `dist/Ceramic-Sine-0.1.0-Windows-Setup.exe`.

### Vérifications

Le test charge le VST3 avec Pedalboard (`pip install pedalboard numpy`) :

```powershell
python tests/smoke.py --plugin "build/CeramicSine_artefacts/Release/VST3/Ceramic Sine.vst3/Contents/x86_64-win/Ceramic Sine.vst3"
```

Il vérifie les quatre modes sur une voyelle synthétique, les deux contrôles, le silence, la stabilité selon la taille des blocs et des paramètres aléatoires de 22,05 à 192 kHz. `--speech` télécharge les deux phrases de démonstration de Philip Rubin pour un essai supplémentaire. `--installed` cible le bundle installé pour l'utilisateur courant.

## Références

- [Philip Rubin — Sinewave Synthesis](https://philiprubin.me/sws-information)
- [Remez et al., 1981 — Speech Perception Without Traditional Speech Cues](https://www.science.org/doi/10.1126/science.7233191)
- [Andrew Huang & Undulae — Vowel synthesis blew my mind](https://youtu.be/a1FPoOtrEQk)

Projet indépendant de Ceramic Vowel Synth. Le moteur, l'interface et les sources ne dépendent d'aucun autre projet du dépôt d'origine.

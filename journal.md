## TP 07

### Étape 2 — Durées des runs

| Run     | Heure | Durée | Lien du run |
| ------- | ----- | ----- | ----------- |
| prévu   | 14:25 | ~1 min | —           |
| 1er run | 15:35 | 23 s  | https://github.com/CelienLR/demo-cicd-celien/actions/runs/48083160212/attempts/1 |
| 2e run  | 15:36 | 17 s  | https://github.com/CelienLR/demo-cicd-celien/actions/runs/48083160212/attempts/2 |

- Écart : prévu ~1 min, réel ~20 s ; le projet a peu de dépendances, le téléchargement Maven est court.
- Cache 1er run : `maven cache is not found`
- Cache 2e run : `Cache restored from key: setup-java-Linux-x64-maven-d487742443d557c93d7fb93a80484cbf4450c57ce808688bc68ea41629cddc6f`

### Étape 7 — `maven.compiler.release` à 25

- Prédiction : `build (21)` échoue à la compilation, `build (25)` reste vert.
- Run : https://github.com/CelienLR/demo-cicd-celien/actions/runs/48073270687
- Erreur exacte de `build (21)` : `[ERROR] Failed to execute goal org.apache.maven.plugins:maven-compiler-plugin:3.15.0:compile (default-compile) on project demo-cicd: Fatal error compiling: error: release version 25 not supported -> [Help 1]`
- Branche qui compile encore : `build (25)`

### Étapes 9 et 10 — L'artifact

- Prédiction : `/version` répond `0.1.0-SNAPSHOT` ; sans `if-no-files-found`, l'upload d'un dossier inexistant fait passer le job au rouge.
- Réponse de `/version` (jar téléchargé depuis le run https://github.com/CelienLR/demo-cicd-celien/actions/runs/48074036222) : `{"version":"0.1.0-SNAPSHOT"}`
- Upload sans fichier (run https://github.com/CelienLR/demo-cicd-celien/actions/runs/48074711958) : `No files were found with the provided path: dossier-inexistant/. No artifacts will be uploaded.`
- Couleur du job `build (25)` : vert ; artifacts du run : aucun (0).
- Écart : le job reste vert, l'upload ne lève qu'un warning ; sans `if-no-files-found: error`, un livrable manquant passe inaperçu.

### Critère de fin

- Une PR ouverte affiche les deux checks `build (21)` et `build (25)` au vert.

## TP 08

### Couverture (instructions, JaCoCo)

| Moment  | Tests | Couverture `Version` | Couverture `App` |
| ------- | ----- | -------------------- | ---------------- |
| étape 2 | 4     | 72 %                 | 0 %              |
| étape 6 | 7     | 77 %                 | 0 %              |
| étape 8 | 10    | 100 %                | 0 %              |

### Étape 7 — Seuil JaCoCo à 80 % sur `Version`

- Prédiction : `Version` est à 77 % à l'étape 6, sous les 80 %, le build échouera.
- Verdict JaCoCo : `[WARNING] Rule violated for class org.sebsy.cicd.Version: instructions covered ratio is 0.77, but expected minimum is 0.80`


### Étape 12 — SpotBugs refuse la PR

- Prédiction : les deux checks passent au rouge, SpotBugs nomme la comparaison de `String` avec `==`.
- Ligne SpotBugs : `[ERROR] Low: Comparison of String objects using == or != in org.sebsy.cicd.App.health(HttpExchange) [org.sebsy.cicd.App] At App.java:[line 38] ES_COMPARING_STRINGS_WITH_EQ`
- Run rouge : https://github.com/CelienLR/demo-cicd-celien/actions/runs/48263653374

### Étape 18 — Le ruleset refuse la fusion

- Prédiction : retirer le test de `nextPatch` laisse `Version` à 90 %, la PR reste verte et la fusion reste possible ; une faute de style, elle, met `build (21)` et `build (25)` au rouge et bloque la fusion.
- PR #4 (test retiré), zone de fusion : `All checks have passed` · `4 successful checks` · `No conflicts with base branch` · `Merging can be performed automatically.`
- PR #5 (`if` sans accolades), zone de fusion : `Some checks were not successful` · `2 failing, 2 successful checks` · `CI / build (21) (pull_request) Failing after 15s Required` · `CI / build (25) (pull_request) Failing after 19s Required`
- Le seuil JaCoCo ne voit pas qu'un test a disparu tant que la couverture reste au-dessus de 80 %.

## TP 09

### Mesures

| Mesure                                        | Valeur |
| --------------------------------------------- | ------ |
| taille de `demo-cicd:local` (étape 3)         | 463 MB |
| taille de `maven:3.9-eclipse-temurin-25`      | 726 MB |
| contexte avant `.dockerignore` (étape 5)      | 14.71 kB |
| contexte après `.dockerignore`                | 14.71 kB |
| premier build en CI (étape 7)                 | 2 min 00 s (étape Build : 1 min 36 s) |
| second build en CI                            | 28 s (étape Build : 13 s, toutes les couches `CACHED`) |
| visibilité du paquet à sa création (étape 12) | Public |

- Étape 5 : contexte identique avant et après, BuildKit n'envoie déjà que ce que les `COPY` lisent (`pom.xml`, `src`), pas `target/` (2,3 Mo) ni `.git/` (1 Mo) ; le `.dockerignore` protège un futur `COPY . .`.

### Étape 4 — Le cache de couches

- Prédiction : une ligne de `App.java` modifiée, `COPY src ./src` est la première instruction non `CACHED` ; `pom.xml` modifié, c'est `COPY pom.xml .`, et `dependency:go-offline` repart de zéro.
- `App.java` modifié :

  ```text
  #8 [build 2/6] WORKDIR /app
  #8 CACHED
  #9 [build 3/6] COPY pom.xml .
  #9 CACHED
  #10 [build 4/6] RUN mvn -B dependency:go-offline
  #10 CACHED
  #11 [build 5/6] COPY src ./src
  #12 [build 6/6] RUN mvn -B clean package -DskipTests
  ```

- `pom.xml` modifié :

  ```text
  #8 [build 2/6] WORKDIR /app
  #8 CACHED
  #9 [build 3/6] COPY pom.xml .
  #9 DONE 0.0s
  #10 [build 4/6] RUN mvn -B dependency:go-offline
  #10 DONE 30.7s
  #11 [build 5/6] COPY src ./src
  #11 DONE 0.0s
  #12 [build 6/6] RUN mvn -B clean package -DskipTests
  #12 DONE 1.4s
  ```

### Étape 9 — Smoke test rouge

- Prédiction : avec `HEALTH=down`, `/health` répond 503, `curl -f` échoue, le job `image` devient rouge au smoke test et aucune étape ne tourne après.
- Run rouge (PR #8, non fusionnée) : https://github.com/CelienLR/demo-cicd-celien/actions/runs/48316046583 ; étapes après le smoke test : aucune (seuls les `Post` de nettoyage tournent).

  ```text
  32e1bc34e7b0ab90f4bc54fcc0b766df007b68d50a0a6657f5500c2dcbaadf02
  curl: (22) The requested URL returned error: 503
  ##[error]/health KO
  ##[error]Process completed with exit code 1.
  ```

### Étape 11 — Les tags publiés

- Tags du paquet `ghcr.io/celienlr/demo-cicd-celien` (run https://github.com/CelienLR/demo-cicd-celien/actions/runs/48320651278) : `main`, `latest`, `sha-f8a6b8e`.
- Après la prochaine fusion sur `main`, `main` et `latest` désigneront une autre image ; `sha-f8a6b8e` restera sur ce commit.

### Étape 12 — Pull sans authentification

- `docker pull ghcr.io/celienlr/demo-cicd-celien:sha-f8a6b8e` sans `docker login` : OK (`--platform linux/amd64` sur Mac Apple Silicon, l'image n'est construite que pour amd64) ; `/health` → `{"status":"UP"}`, `/version` → `{"version":"0.1.0-SNAPSHOT"}`.

## TP 10

### Étape 1 — Le SHA de `trivy-action` v0.36.0

```text
a9c7b0f06e461e9d4b4d1711f154ee024b8d7ab8	refs/tags/v0.36.0
ed142fd0673e97e23eac54620cfb913e5ce36c25	refs/tags/v0.36.0^{}
```

- Le commit est `ed142fd0…` (ligne `^{}`, le tag annoté déréférencé) ; `a9c7b0f0…` est l'objet tag lui-même.

### Étape 2 — Ce que Trivy trouve

- Run : https://github.com/CelienLR/demo-cicd-celien/actions/runs/48340267634
- CVE la plus grave :

  ```text
  │ org.apache.logging.log4j:log4j-core (app.jar) │ CVE-2021-44228 │ CRITICAL │ fixed  │ 2.14.1            │ 2.15.0, 2.3.1, 2.12.2 │ log4j-core: Remote code execution in Log4j 2.x when logs   │
  ```

- Total : 6 vulnérabilités `HIGH`/`CRITICAL` (système ubuntu 24.04 : 3 HIGH ; jar : 2 CRITICAL, 1 HIGH, toutes sur `log4j-core` 2.14.1).

### Étape 5 — Après la montée de log4j

- Prédiction : le jar ressort propre, mais les 3 HIGH de `libc` (CVE-2026-136270) restent, donc le scan reste rouge.
- Run : https://github.com/CelienLR/demo-cicd-celien/actions/runs/48342087988 ; le jar n'a plus aucune vulnérabilité, le scan reste rouge sur ce qui subsiste :

  ```text
  ghcr.io/celienlr/demo-cicd-celien:ci (ubuntu 24.04)
  Total: 3 (HIGH: 3, CRITICAL: 0)
  │ libc-bin │ CVE-2026-136270 │ HIGH     │ fixed  │ 2.39-0ubuntu8.12  │ 2.39-0ubuntu8.13 │ The OUTPUT_CHARSET environment variable is not sanitized and │
  │ libc6    │                 │          │        │                   │                  │                                                              │
  │ locales  │                 │          │        │                   │                  │                                                              │
  ```

- Composant : le système de l'image de base (`eclipse-temurin:25-jre-noble`, paquets Ubuntu), ni notre code ni une dépendance transitive.

### Étape 13 — Le SBOM

- Ligne `purl` de `log4j-core` dans `bom.json` :

  ```text
        "purl" : "pkg:maven/org.apache.logging.log4j/log4j-core@2.26.1?type=jar",
  ```

- Composants livrés : 2 (`log4j-core` et `log4j-api` 2.26.1), en plus du composant principal `demo-cicd` décrit dans `metadata`.
- JUnit n'y est pas : `<scope>test</scope>` sur `junit-jupiter` dans le `pom.xml`, il ne sert qu'aux tests et n'est pas livré.

## TP 11

### Étapes 4 à 6 — Versions calculées par release-please

| PR fusionnée | Version attendue (heure) | Version proposée |
| ------------ | ------------------------ | ---------------- |
| `fix: …`     | 0.1.1 (09:46)            | 0.1.1            |
| `feat: …`    | 0.2.0 (09:52)            | 0.2.0            |
| `feat!: …`   | 1.0.0 (10:10)            | 1.0.0            |

- Après le `fix:`, la Release PR #20 (`chore(main): release 0.1.1`) modifie trois fichiers : `pom.xml` (`0.1.0-SNAPSHOT` → `0.1.1`), `.release-please-manifest.json` (`0.1.0` → `0.1.1`) et un nouveau `CHANGELOG.md` (section « Bug Fixes »).

### Étapes 7 et 8 — Les checks de la Release PR

- 10:24, Release PR #20 sans y toucher : 0 check (« No checks reported »).
- Prédiction après fermeture puis réouverture : 6 checks, comme sur nos PR (`build (21)`, `build (25)`, `Tests (JDK 21)`, `Tests (JDK 25)`, `image`, `Trivy`).
- Après réouverture : 6 checks sur le commit (`gh pr checks 20`), dont 4 dans la zone de fusion (`build (21)`, `build (25)`, `image`, `Trivy`) ; les 2 `Tests (JDK …)` de dorny n'apparaissent que dans l'onglet Checks.

### Étape 9 — Après la fusion de la Release PR

- Tag : `v1.0.0` (GitHub Release `v1.0.0` publiée par `github-actions[bot]`, `pom.xml` en `1.0.0`). Début du CHANGELOG :

  ```text
  # Changelog

  ## [1.0.0](https://github.com/CelienLR/demo-cicd-celien/compare/v0.1.0...v1.0.0) (2026-12-10)
  ```

- `image.yml` ne s'est pas lancé sur le tag : seul le push de la fusion sur `main` l'a déclenché. Le tag a été poussé par release-please avec le `GITHUB_TOKEN`, qui ne déclenche aucun autre workflow.

### Étapes 13 et 14 — Release à la main

- `gh release create v0.0.1-test --generate-notes` avec mon jeton : `image.yml` s'est lancé sur le tag (run https://github.com/CelienLR/demo-cicd-celien/actions/runs/48530508061) et a publié l'image `0.0.1-test`, contre-exemple de l'étape 9.
- Première section des notes générées :

  ```text
  ## What's Changed
  • fix: /health et /version ne répondent plus sur leurs sous-chemins by @CelienLR in https://github.com/CelienLR/demo-cicd-celien/pull/26
  • chore(main): release 1.0.2 by @github-actions[bot] in https://github.com/CelienLR/demo-cicd-celien/pull/27
  ```

- Le CHANGELOG (section `1.0.2`) porte en plus un numéro de version et une date, et range le changement par type (« Bug Fixes », lien vers le commit) ; les notes générées listent les PR en vrac, PR de release comprise.

## TP 12

### Étape 3 — L'attente d'approbation

- Run https://github.com/CelienLR/demo-cicd-celien/actions/runs/48535917804, statut `waiting` : « CelienLR requested your review to deploy to production ».
- Qui peut approuver : seul `CelienLR`, unique required reviewer de `production` (« Prevent self-review » désactivé, sinon personne ne pourrait approuver).

### Étapes 6 et 7 — Deux versions, chacune prouvée

- Run 48535917804, lancé à 12:29, tag `1.0.2` : `/version : {"version":"1.0.2"}`
- Run 48536627308, lancé à 12:33, tag `1.0.1` : `/version : {"version":"1.0.1"}`
- Rollback de 1.0.2 vers 1.0.1 : 19 s du lancement au vert (11:33:42 → 11:34:01 UTC), approbation comprise.

## TP 07

### Étape 2 — Durées des runs

| Run     | Heure | Durée | Lien du run |
| ------- | ----- | ----- | ----------- |
| prévu   | 14:25 | ~1 min | —           |
| 1er run | 14:26 | 21 s  | https://github.com/CelienLR/demo-cicd-celien/actions/runs/48070111716/attempts/1 |
| 2e run  | 14:26 | 19 s  | https://github.com/CelienLR/demo-cicd-celien/actions/runs/48070111716/attempts/2 |

- Écart : prévu ~1 min, réel ~20 s ; le projet a peu de dépendances, le téléchargement Maven est court.
- Cache 1er run : `maven cache is not found`
- Cache 2e run : `Cache restored from key: setup-java-Linux-x64-maven-d487742443d557c93d7fb93a80484cbf4450c57ce808688bc68ea41629cddc6f`

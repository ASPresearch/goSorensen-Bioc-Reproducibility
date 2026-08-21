# Reproducibility analysis across Bioconductor releases

This repository documents a reproducibility analysis performed in the context of the `goSorensen` manuscript.

The purpose of the analysis is to evaluate how numerical results obtained with `goSorensen` may vary across Bioconductor releases due to changes in the associated annotation resources.

The same R workflow was executed under three Bioconductor releases:

- Bioconductor 3.21
- Bioconductor 3.22
- Bioconductor 3.23

using the official Bioconductor Docker images.

The analysis shows that differences across releases appear already at the enrichment stage, before the calculation of Sørensen-Dice dissimilarities. In particular, the size of the gene universe, the number of GO terms considered, and the resulting enrichment tables may change across releases. These differences subsequently propagate to the Sørensen-Dice dissimilarities and equivalence tests.

The results reported by the reviewer of the manuscript were reproduced using Bioconductor 3.22.

---

## Repository contents

The repository contains:

```text
.
├── README.md
├── compare_bioc_versions.R
├── Dockerfile.3.21
├── Dockerfile.3.22
├── Dockerfile.3.23
└── results
    ├── results-3.21.txt
    ├── results-3.22.txt
    └── results-3.23.txt
```

The Docker images themselves are not stored in the repository. They are downloaded from the official Bioconductor Docker repository and extended locally with the packages required for the analysis.

---

## Requirements

To reproduce the analysis, only Docker is required.

A local installation of R or Bioconductor is not necessary.

The analysis was performed using Docker Desktop under Windows with the WSL2 backend, but the same procedure can also be used under Linux or macOS.

---

## Bioconductor Docker images

The official Bioconductor Docker images can be downloaded with:

```bash
docker pull bioconductor/bioconductor_docker:RELEASE_3_21
docker pull bioconductor/bioconductor_docker:RELEASE_3_22
docker pull bioconductor/bioconductor_docker:RELEASE_3_23
```

These base images do not necessarily contain all the packages required for this analysis. Therefore, three small derived images are built using the corresponding Dockerfiles included in this repository.

For example, `Dockerfile.3.21` contains:

```dockerfile
FROM bioconductor/bioconductor_docker:RELEASE_3_21

RUN R -e "BiocManager::install(c('goSorensen','org.Hs.eg.db','GO.db'), ask=FALSE, update=FALSE)"
```

The equivalent Dockerfiles are provided for Bioconductor 3.22 and 3.23.

---

## Building the analysis environments

From the root directory of this repository, build the three Docker images with:

```bash
docker build -f Dockerfile.3.21 -t gosorensen-bioc:3.21 .
docker build -f Dockerfile.3.22 -t gosorensen-bioc:3.22 .
docker build -f Dockerfile.3.23 -t gosorensen-bioc:3.23 .
```

The resulting environments contain the versions of `goSorensen`, `GO.db` and `org.Hs.eg.db` corresponding to each Bioconductor release.

In the reproducibility analysis reported here, the relevant package versions were:

| Bioconductor | R | goSorensen | GO.db | org.Hs.eg.db |
|---|---|---|---|---|
| 3.21 | 4.5.2 | 1.10.0 | 3.21.0 | 3.21.0 |
| 3.22 | 4.5.2 | 1.12.0 | 3.22.0 | 3.22.0 |
| 3.23 | 4.6.1 | 1.14.0 | 3.23.1 | 3.23.1 |

---

## Running the analysis

The same script, `compare_bioc_versions.R`, is executed in each environment.

The script records:

- R version
- Bioconductor version
- `goSorensen` version
- `GO.db` version
- `org.Hs.eg.db` version
- size of the gene universe
- number of GO Biological Process terms evaluated at level 4
- number of enriched terms in each gene list
- enrichment contingency table for the `atlas` and `sanger` lists
- Sørensen-Dice equivalence test for `atlas` versus `sanger`
- pairwise equivalence-threshold dissimilarity matrix
- complete `sessionInfo()`

### Linux and macOS

From the repository directory:

```bash
docker run --rm \
  -v "${PWD}:/work" \
  gosorensen-bioc:3.21 \
  Rscript --vanilla /work/compare_bioc_versions.R /work/results_3_21
```

For Bioconductor 3.22:

```bash
docker run --rm \
  -v "${PWD}:/work" \
  gosorensen-bioc:3.22 \
  Rscript --vanilla /work/compare_bioc_versions.R /work/results_3_22
```

For Bioconductor 3.23:

```bash
docker run --rm \
  -v "${PWD}:/work" \
  gosorensen-bioc:3.23 \
  Rscript --vanilla /work/compare_bioc_versions.R /work/results_3_23
```

### Windows PowerShell

From the repository directory:

```powershell
docker run --rm `
  -v "${PWD}:/work" `
  gosorensen-bioc:3.21 `
  Rscript --vanilla /work/compare_bioc_versions.R /work/results_3_21
```

For Bioconductor 3.22:

```powershell
docker run --rm `
  -v "${PWD}:/work" `
  gosorensen-bioc:3.22 `
  Rscript --vanilla /work/compare_bioc_versions.R /work/results_3_22
```

For Bioconductor 3.23:

```powershell
docker run --rm `
  -v "${PWD}:/work" `
  gosorensen-bioc:3.23 `
  Rscript --vanilla /work/compare_bioc_versions.R /work/results_3_23
```

---

## Summary of results

The three executions produced different results already at the enrichment stage.

| Quantity | Bioconductor 3.21 | Bioconductor 3.22 | Bioconductor 3.23 |
|---|---:|---:|---:|
| Gene universe size | 193430 | 193613 | 193797 |
| BP level-4 GO terms evaluated | 3366 | 3381 | 3323 |
| Enriched terms in `atlas` | 388 | 390 | 292 |
| Enriched terms in `sanger` | 231 | 231 | 155 |
| Sørensen dissimilarity, atlas vs sanger | 0.3505654 | 0.3429952 | 0.4138702 |
| Equivalence-test p-value | 1.305e-05 | 2.238e-06 | 0.1356 |

These results show that the differences between releases are not introduced only during the final Sørensen-Dice calculation.

The inputs to that calculation already differ because the underlying Bioconductor annotation resources evolve between releases.

---

## Atlas versus Sanger enrichment tables

The corresponding contingency tables also differ.

### Bioconductor 3.21

```text
                 Enriched in sanger
Enriched in atlas TRUE FALSE
            TRUE   201   187
            FALSE   30  2948
```

### Bioconductor 3.22

```text
                 Enriched in sanger
Enriched in atlas TRUE FALSE
            TRUE   204   186
            FALSE   27  2964
```

### Bioconductor 3.23

```text
                 Enriched in sanger
Enriched in atlas TRUE FALSE
            TRUE   131   161
            FALSE   24  3007
```

The changes in these enrichment tables propagate directly to the corresponding Sørensen-Dice dissimilarities and equivalence tests.

---

## Equivalence-threshold dissimilarity matrices

The pairwise dissimilarity matrices also vary across Bioconductor releases.

For example, the `atlas` versus `sanger` equivalence-threshold dissimilarity was:

```text
Bioconductor 3.21: 0.4508853
Bioconductor 3.22: 0.4606465
Bioconductor 3.23: 0.4962106
```

The complete matrices are available in the corresponding result files.

---

## Interpretation

This analysis illustrates an important reproducibility issue in enrichment-based workflows.

`goSorensen` operates on enrichment results derived from Gene Ontology and organism-specific annotations. These annotation resources are actively maintained and updated across Bioconductor releases.

Consequently, rerunning exactly the same analysis with a different Bioconductor release may result in:

- a different gene universe,
- a different set of GO terms,
- different enrichment results,
- different contingency tables,
- and therefore different downstream Sørensen-Dice dissimilarities and equivalence-test results.

This behaviour does not necessarily indicate a lack of reproducibility of the statistical method itself. Rather, it reflects the evolution of the underlying biological annotation resources used as input to the analysis.

For this reason, the Bioconductor release and the relevant annotation-package versions should be reported whenever numerical reproducibility of enrichment analyses is important.

---

## Relation to the manuscript revision

The numerical results reported by the reviewer were reproduced using Bioconductor 3.22, which was the current Bioconductor release at the time of the review.

For the revised manuscript, all examples were recalculated consistently using Bioconductor 3.23, which was the current release at the time the revised manuscript was prepared.

The manuscript therefore explicitly states the computational environment used for its examples and notes that recalculating the examples under another Bioconductor release may yield different numerical results.

---

## Reproducibility

The purpose of this repository is to make the comparison itself reproducible.

The official Bioconductor Docker images provide the base computational environments, while the Dockerfiles included here install the corresponding release-specific versions of the packages required by the analysis.

Running `compare_bioc_versions.R` in each environment reproduces the outputs stored in the `results` directory.

---

## Software

The analysis uses:

- R
- Bioconductor
- goSorensen
- GO.db
- org.Hs.eg.db
- Docker

For full package information and dependency versions, see the `sessionInfo()` output included in each result file.

---

## Citation

If this reproducibility analysis is used in connection with the `goSorensen` manuscript, please cite the corresponding article and the `goSorensen` package.

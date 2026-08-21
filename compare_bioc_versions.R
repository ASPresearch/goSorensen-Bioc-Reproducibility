suppressPackageStartupMessages({
  library(BiocManager)
  library(goSorensen)
  library(org.Hs.eg.db)
  library(GO.db)
})

args <- commandArgs(trailingOnly = TRUE)

if (length(args) != 1) {
  stop("Usage: Rscript compare_bioc_versions.R <output_dir>")
}

output_dir <- args[1]

dir.create(output_dir, showWarnings = FALSE, recursive = TRUE)

sink(file.path(output_dir, "results.txt"), split = TRUE)

cat("\n============================\n")
cat("SESSION INFORMATION\n")
cat("============================\n\n")

cat("R version: ", R.version.string, "\n")
cat("Bioconductor version: ", as.character(BiocManager::version()), "\n")
cat("goSorensen: ", as.character(packageVersion("goSorensen")), "\n")
cat("GO.db: ", as.character(packageVersion("GO.db")), "\n")
cat("org.Hs.eg.db: ", as.character(packageVersion("org.Hs.eg.db")), "\n\n")

data("allOncoGeneLists")

humanEntrezIDs <- keys(
  org.Hs.eg.db,
  keytype = "ENTREZID"
)

cat("Number of genes in universe:", length(humanEntrezIDs), "\n")

cat("\n============================\n")
cat("ENRICHMENT MATRIX\n")
cat("============================\n")

enrichedInBP4 <- enrichedIn(
  allOncoGeneLists,
  geneUniverse = humanEntrezIDs,
  orgPackg = "org.Hs.eg.db",
  onto = "BP",
  GOLevel = 4
)

cat("Dimensions:", paste(dim(enrichedInBP4), collapse = " x "), "\n")
cat("Number of GO terms evaluated:",
    attr(enrichedInBP4, "nTerms"), "\n")

cat("Number enriched per gene list:\n")
print(colSums(enrichedInBP4))

saveRDS(
  enrichedInBP4,
  file = file.path(output_dir, "enrichedInBP4.rds")
)

cat("\n============================\n")
cat("ATLAS vs SANGER CONTINGENCY TABLE\n")
cat("============================\n")

cont_atlas.sanger_BP4 <- buildEnrichTable(
  allOncoGeneLists$atlas,
  allOncoGeneLists$sanger,
  listNames = c("atlas", "sanger"),
  geneUniverse = humanEntrezIDs,
  orgPackg = "org.Hs.eg.db",
  onto = "BP",
  GOLevel = 4
)

print(cont_atlas.sanger_BP4)

saveRDS(
  cont_atlas.sanger_BP4,
  file = file.path(output_dir, "cont_atlas_sanger_BP4.rds")
)

cat("\n============================\n")
cat("ALL PAIRWISE CONTINGENCY TABLES\n")
cat("============================\n")

cont_all_BP4 <- buildEnrichTable(
  allOncoGeneLists,
  geneUniverse = humanEntrezIDs,
  orgPackg = "org.Hs.eg.db",
  onto = "BP",
  GOLevel = 4
)

saveRDS(
  cont_all_BP4,
  file = file.path(output_dir, "cont_all_BP4.rds")
)

cat("\n============================\n")
cat("ATLAS vs SANGER EQUIVALENCE TEST\n")
cat("============================\n")

eqTest_atlas.sanger_BP4 <- equivTestSorensen(
  allOncoGeneLists$atlas,
  allOncoGeneLists$sanger,
  listNames = c("atlas", "sanger"),
  geneUniverse = humanEntrezIDs,
  orgPackg = "org.Hs.eg.db",
  onto = "BP",
  GOLevel = 4,
  d0 = 0.4444,
  conf.level = 0.95
)

print(eqTest_atlas.sanger_BP4)

saveRDS(
  eqTest_atlas.sanger_BP4,
  file = file.path(output_dir, "eqTest_atlas_sanger_BP4.rds")
)

cat("\n============================\n")
cat("DISSIMILARITY MATRIX\n")
cat("============================\n")

dissMatrx_BP4 <- sorenThreshold(
  allOncoGeneLists,
  geneUniverse = humanEntrezIDs,
  orgPackg = "org.Hs.eg.db",
  onto = "BP",
  GOLevel = 4
)

print(dissMatrx_BP4)

saveRDS(
  dissMatrx_BP4,
  file = file.path(output_dir, "dissMatrx_BP4.rds")
)

cat("\n============================\n")
cat("FULL SESSION INFO\n")
cat("============================\n\n")

print(sessionInfo())

sink()
library(ggplot2)

# Read the selected sample ID
args <- commandArgs(trailingOnly = TRUE)

if (length(args) != 1L) {
    stop("Usage: Rscript scripts/plot_goat_pca.R SAMPLE_ID")
}

my_goat <- args[1]

# Input files
prefix <- "results/joint/pca/goats.pca.complete"

metadata_file <- "data/metadata/goats/goats.population.tsv"

# Read PCA coordinates and eigenvalues
pca <- read.table(
    paste0(prefix, ".eigenvec"),
    header = FALSE,
    stringsAsFactors = FALSE
)

eigenvalues <- scan(
    paste0(prefix, ".eigenval"),
    quiet = TRUE
)

colnames(pca) <- c(
    "FID", "sample",
    paste0("PC", seq_len(ncol(pca) - 2))
)

# Read geographic metadata
metadata <- read.delim(
    metadata_file,
    stringsAsFactors = FALSE
)

# Validate sample IDs
stopifnot(
    !anyDuplicated(pca$sample),
    !anyDuplicated(metadata$sample),
    setequal(pca$sample, metadata$sample),
    my_goat %in% pca$sample
)

# Match PCA coordinates to geographic metadata
pca$region <- metadata$region[
    match(pca$sample, metadata$sample)
]

# Calculate explained variance
# Treat negligible negative eigenvalues as numerical noise
stopifnot(
    length(eigenvalues) == nrow(pca),
    all(eigenvalues >= -1e-8)
)

eigenvalues <- pmax(eigenvalues, 0)
variance <- 100 * eigenvalues / sum(eigenvalues)

# Geographic colours
colours <- c(
    "Iranian Azerbaijan" = "#377EB8",
    "Zagros"             = "#E69F00",
    "Alborz"             = "#009E73",
    "Markazi"            = "#984EA3"
)

stopifnot(all(pca$region %in% names(colours)))

# Separate the selected individual
other_goats <- pca[pca$sample != my_goat, ]
selected_goat <- pca[pca$sample == my_goat, ]

# Count LD-pruned SNPs
n_snps <- length(readLines(
    "results/joint/pca/goats.ld.complete.prune.in"
))

# Plot PCA
p <- ggplot(pca, aes(x = PC1, y = PC2)) +
    geom_hline(
        yintercept = 0,
        colour = "grey85"
    ) +
    geom_vline(
        xintercept = 0,
        colour = "grey85"
    ) +
    geom_point(
        data = other_goats,
        aes(fill = region),
        shape = 21,
        size = 4,
        colour = "black",
        stroke = 0.4
    ) +
    geom_point(
        data = selected_goat,
        aes(fill = region),
        shape = 23,
        size = 6,
        colour = "black",
        stroke = 1.2,
        show.legend = FALSE
    ) +
    geom_text(
        data = selected_goat,
        label = "My goat",
        vjust = -1.5,
        fontface = "bold",
        size = 4.5
    ) +
    scale_fill_manual(
        values = colours,
        name = "Geographic region"
    ) +
    scale_y_continuous(
        expand = expansion(mult = c(0.1, 0.2))
    ) +
    labs(
        title = "Population structure of Iranian wild goats",
        subtitle = sprintf(
            "%d individuals | %d LD-pruned SNPs",
            nrow(pca), n_snps
        ),
        x = sprintf("PC1 (%.2f%%)", variance[1]),
        y = sprintf("PC2 (%.2f%%)", variance[2]),
        caption = paste("Selected individual:", my_goat)
    ) +
    theme_classic(base_size = 13) +
    theme(
        plot.title = element_text(face = "bold"),
        legend.position = "bottom",
        legend.direction = "horizontal"
    ) +
    guides(fill = guide_legend(nrow = 2))

# Save the personalised plot
outfile <- file.path(
    "results/joint/pca",
    paste0(my_goat, ".pca.png")
)

ggsave(
    outfile,
    plot = p,
    width = 8,
    height = 6,
    dpi = 300,
    bg = "white"
)

cat("Selected individual:", my_goat, "\n")
cat("PC1:", round(variance[1], 2), "%\n")
cat("PC2:", round(variance[2], 2), "%\n")
cat("Plot saved to:", outfile, "\n")

#!/usr/bin/env bash
set -e

if [ -z "$CONDA_PREFIX" ]; then
  echo "Error: No active Conda environment detected. Activate your environment first."
  exit 1
fi

REPO_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"

Rscript --vanilla - <<'RS'
required <- c(
  "ggplot2", "ape", "phangorn", "stringr", "data.table",
  "dplyr", "R.utils", "openxlsx", "phytools", "TreeTools"
)
missing <- required[!vapply(required, requireNamespace, logical(1), quietly = TRUE)]

if (length(missing)) {
  message("Installing missing R packages from CRAN: ", paste(missing, collapse = ", "))
  install.packages(missing, repos = "https://cloud.r-project.org")
}

missing <- required[!vapply(required, requireNamespace, logical(1), quietly = TRUE)]
if (length(missing)) {
  stop("Could not install required R package(s): ", paste(missing, collapse = ", "))
}
RS

cat << INNER_EOF > "$CONDA_PREFIX/bin/EMERGENe"
#!/usr/bin/env bash
exec Rscript "$REPO_DIR/R/EMERGENe.R" "\$@"
INNER_EOF

chmod +rx "$CONDA_PREFIX/bin/EMERGENe"
echo "Success: 'EMERGENe' registered in $CONDA_PREFIX/bin/EMERGENe"

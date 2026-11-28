# =============================================================================
# 00 · Instala los paquetes que falten (solo hace algo la primera vez)
# fwildclusterboot se baja de r-universe porque no siempre está en CRAN.
# =============================================================================

paquetes <- c("tidyverse", "readxl", "writexl", "fixest", "fwildclusterboot", "dqrng", "clubSandwich",
              "sandwich", "geosphere", "sf", "patchwork", "scales")

install.packages(setdiff(paquetes, rownames(installed.packages())),
                 repos = c("https://s3alfisc.r-universe.dev", "https://cloud.r-project.org"))

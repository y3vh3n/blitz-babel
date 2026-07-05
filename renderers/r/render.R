args <- as.integer(commandArgs(trailingOnly = TRUE))
vals <- args[1:4]
xs <- c(20, 80, 140, 200)

tier <- function(v) {
    if (v < 20) return(c(128,128,128))
    if (v < 35) return(c(200,60,60))
    if (v < 50) return(c(220,140,40))
    if (v < 65) return(c(220,210,60))
    if (v < 80) return(c(110,200,90))
    if (v < 92) return(c(70,190,210))
    return(c(190,90,220))
}

cat("P3\n240 120\n255\n")
for (y in 0:119) {
    for (x in 0:239) {
        r <- 13; g <- 17; b <- 23
        for (i in 1:4) {
            h <- as.integer(vals[i] / 100 * 90 + 0.5)
            if (x >= xs[i] && x < xs[i] + 30 && y >= 110 - h && y < 110) {
                c3 <- tier(vals[i])
                r <- c3[1]; g <- c3[2]; b <- c3[3]
            }
        }
        cat(sprintf("%d %d %d\n", r, g, b))
    }
}

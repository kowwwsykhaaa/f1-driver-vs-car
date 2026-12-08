library(lme4)
library(performance)

m <- readRDS("r/model1.rds")

cat("singular fit:", isSingular(m), "\n")
cat("converged:", is.null(m@optinfo$conv$lme4$messages), "\n")

png("r/diagnostics.png", width = 1400, height = 1000, res = 130)
print(check_model(m))
dev.off()

png("r/random_effects_qq.png", width = 1200, height = 600, res = 120)
par(mfrow = c(1, 2))
re <- ranef(m)
qqnorm(re$driver_id[[1]], main = "Driver effects"); qqline(re$driver_id[[1]])
qqnorm(re$car[[1]], main = "Car effects"); qqline(re$car[[1]])
dev.off()
# this is fromBowen Chen at
# https://rpubs.com/cbw1243/mle
library(bbmle)

n <- 1000
x <- rnorm(n,2,3) # with mean = 2, sd = 3. (true parameter)

LL <- function(beta, sigma)
{
  R = dnorm(x, beta, sigma, log = TRUE)
  -sum(R)
}

# he seems to use beta for the mean here as opposed to the usual mu. 
# sigma is fine, though, that's the SD and is common.

# lists in R are for keeping things in one place but separate.
besig <- list(beta = 0, sigma = 1)

# mle2 uses "optim()" under ht ehood.
# f <- mle2(LL, start = besig, lower = c(-Inf, 0), upper = c(Inf, Inf), method = 'L-BFGS-B')
f <- mle2(LL, start = besig, lower = c(-100, 0), upper = c(100, 100), method = 'L-BFGS-B')

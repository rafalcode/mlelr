# thi sis a simple PCA exercise, getting hte x compomenet from prcomp
# rathe rthan depending on ggplot's autoplot.
library(ggplot2)
library(Cairo)

df <- read.table("kjans.txt", header=T)

pca <- prcomp(df[3:8])

# Scatterplot
CairoPNG("pcakj.png", 800, 800)
gg <- ggplot(pca$x, aes(x=PC1, y=PC2)) + 
    geom_point(aes(col=df$Y)) # actually, yes, follows order.

#   geom_point(aes(col=state, size=popdensity)) + 
#   geom_smooth(method="loess", se=F) + 
#   xlim(c(0, 0.1)) + 
#   ylim(c(0, 500000)) + 
#   labs(subtitle="Area Vs Population", 
#        y="Population", 
#        x="Area", 
#        title="Scatterplot", 
#        caption = "Source: midwest")

# png("gg0.png")
show(gg)
dev.off()

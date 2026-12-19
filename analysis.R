library(ggplot2)
library(igraph)

dir.create("output", showWarnings = FALSE)
cases <- read.csv("data/cases.csv", check.names = FALSE)
names(cases)[names(cases) == "Country/Region"] <- "country"
cases$Date <- as.Date(cases$Date)
stopifnot(!anyNA(cases$Date), all(c("Confirmed", "Recovered", "Deaths") %in% names(cases)))

# Aggregate provincial records by country and date before comparisons.
country_day <- aggregate(cbind(Confirmed, Recovered, Deaths) ~ country + Date,
                         data = cases, FUN = sum, na.rm = TRUE)
latest <- subset(country_day, Date == max(Date))
latest <- latest[order(latest$Confirmed, decreasing = TRUE), ]
top <- head(latest, 15)
top$country <- factor(top$country, levels = rev(top$country))

plot_cases <- ggplot(top, aes(country, Confirmed)) +
  geom_col(fill = "#12664f") + coord_flip() + theme_minimal() +
  labs(title = "Reported cumulative cases", subtitle = as.character(max(cases$Date)),
       x = NULL, y = "Confirmed cases")
ggsave("output/top-countries.png", plot_cases, width = 8, height = 5, dpi = 160)

selected <- subset(country_day, country %in% head(latest$country, 4))
trend <- ggplot(selected, aes(Date, Confirmed, colour = country)) +
  geom_line(linewidth = 0.8) + theme_minimal() +
  labs(title = "Historical reported case trajectories", y = "Cumulative confirmed cases", colour = "Country")
ggsave("output/case-trajectories.png", trend, width = 8, height = 5, dpi = 160)

# The 2020 project supplied an illustrative directed travel network.
edges <- read.csv("data/travel-edges.csv")
aliases <- c(Japon = "Japan", Korea = "South Korea", Philophines = "Philippines")
for (column in c("from", "to")) {
  matched <- edges[[column]] %in% names(aliases)
  edges[[column]][matched] <- unname(aliases[edges[[column]][matched]])
}
g <- graph_from_data_frame(unique(edges), directed = TRUE)
metrics <- data.frame(
  node = V(g)$name, in_degree = degree(g, mode = "in"),
  out_degree = degree(g, mode = "out"), betweenness = betweenness(g, directed = TRUE),
  hub_score = hub_score(g)$vector, authority_score = authority_score(g)$vector
)
set.seed(2020)
communities <- cluster_label_prop(as_undirected(g, mode = "collapse"))
metrics$community <- membership(communities)[metrics$node]
write.csv(metrics, "output/network-metrics.csv", row.names = FALSE)
write.csv(latest, "output/latest-country-counts.csv", row.names = FALSE)

set.seed(2020)
png("output/travel-network.png", width = 1250, height = 900, res = 150)
plot(g, layout = layout_with_fr(g), vertex.size = 9, vertex.label.cex = 0.7,
     vertex.color = "#A4D7C2", edge.arrow.size = 0.35,
     main = "Illustrative directed travel network")
dev.off()
stopifnot(nrow(country_day) > 0, vcount(g) > 0, ecount(g) > 0, !anyNA(metrics$community))
cat(sprintf("Analyzed %d records; %d network nodes and %d edges.\n",
            nrow(cases), vcount(g), ecount(g)))

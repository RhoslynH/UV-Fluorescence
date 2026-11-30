#load packages#

library(ape)
library(ggtree)
library(ggplot2)
library(dplyr)
library(ggnewscale)

#load tree and metadata
tree <- read.tree("PATH/tree.nwk")

metadata <- read_excel(
    "PATH/comp_data.xlsx"
)

metadata<-as.data.frame(metadata)
names(metadata)[names(metadata)=="species"]<-"tip"

#check that names match on tops and metadata
tree$tip.label
metadata$tip

#identify missing names
setdiff(tree$tip.label, metadata$tip)
setdiff(metadata$tip, tree$tip.label)

#ensure categorical variables are factors
metadata <- metadata %>%
    mutate(
        crypsis = factor(crypsis),
        UV  = factor(UV)
    )

#define custom colour scheme
branch_colours <- c(
    "0" = "#E41A1C",
    "1" = "#4DAF4A"
)

label_colours <- c(
    "0" = "#984EA3",
    "1" = "#377EB8"
)

#attach labels to tree
tree_plot <- ggtree(tree, branch.length = "none") %<+% metadata

#plot and save tree
p <- tree_plot +

    geom_tree(
        aes(color = crypsis),
        linewidth = 0.5
    ) +

    scale_color_manual(
        name = "crypsis",
        values = branch_colours,
        na.value = "grey70"
    ) +

    ggnewscale::new_scale_color() +

    geom_tiplab(
        aes(color = UV),
        size = 1.75,
        fontface = "italic",
        offset = 0.02
    ) +

    scale_color_manual(
        name = "Tip group",
        values = label_colours,
        na.value = "black"
    ) +

coord_cartesian(clip="off")+

theme_tree()+

    theme(
        legend.position = "none",
        legend.title = element_text(face = "bold"), 
        legend.text = element_text(size = 7), 
        plot.margin = margin(10, 70, 10, 10)
    )

p

ggsave("PATH/tree.svg", units = "mm",
       plot = p, device = "svg", width = 90, height = 190)

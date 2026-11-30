library(taxize)
library(dplyr)
library(caper)
library(ape)

####BUILD TREE#####

museum_data <- read_excel("PATH/comp_data.xlsx")

#retrieving NCBI classifications per species (ensuring no typos or duplications in dataframe species names)
moth2<- classification(museum_data$species, db="ncbi")

#creating tree dataframe from list of species NCBI IDs
tree <- class2tree(moth2, check = TRUE)

#plot tree
plot(tree, cex=1, show.node.label = TRUE,
     label.offset = 0.3)
print(tree)

####COMPARATIVE ANALYSIS####
#Compare tree to museum_data, by species
#Create phylo object from tree made previously.
tree.phylo <- tree$phylo

write.tree(tree.phylo, file = "PATH/tree.nwk")
tree.phylo<-read.tree(file = "PATH/tree.nwk")

#Make museum_data a dataframe
museum_data <- as.data.frame(museum_data)

#Convert predator defences to factors, and UV presence to numeric
museum_data$UV <- as.numeric(museum_data$UV)
museum_data$spine <- as.factor(museum_data$spine)
museum_data$hair <- as.factor(museum_data$hair)
museum_data$aposematism <- as.factor(museum_data$aposematism)
museum_data$crypsis <- as.factor(museum_data$crypsis)
museum_data$eyespots <- as.factor(museum_data$eyespots)

#Run phylogenetically controlled binomial models between presence of UV and presence of predator defence, using the tree made and species name from museum_data dataframe to control for relatedness.
model_aposematism_test<-binaryPGLMM(UV ~ aposematism, phy=tree.phylo, museum_data)
model_crypsis_test<-binaryPGLMM(UV ~ crypsis, phy=tree.phylo, museum_data)
model_eyespots_test<-binaryPGLMM(UV ~ eyespots, phy=tree.phylo, museum_data)
model_hair_test<-binaryPGLMM(UV ~ hair, phy=tree.phylo, museum_data)
model_spine_test<-binaryPGLMM(UV ~ spine, phy=tree.phylo, data=museum_data)

#Retrieving the standard errors for each predator defence trait
model_aposematism_noint<-binaryPGLMM(UV ~ -1 + aposematism, phy=tree.phylo, museum_data)
model_crypsis_noint<-binaryPGLMM(UV ~ -1 + crypsis, phy=tree.phylo, museum_data)
model_eyespots_noint<-binaryPGLMM(UV ~ -1 + eyespots, phy=tree.phylo, museum_data)
model_hair_noint<-binaryPGLMM(UV ~ -1 + hair, phy=tree.phylo, museum_data)
model_spine_noint<-binaryPGLMM(UV ~ -1 + spine, phy=tree.phylo, museum_data)

#extract predictions with confidence intervals

# Put all models in a named list
models <- list(
  aposematism = model_aposematism_noint,
  crypsis      = model_crypsis_noint,
  eyespots      = model_eyespots_noint,
  hair = model_hair_noint,
  spine = model_spine_noint
)

prob_results <- lapply(names(models), function(x) {
  
  mod <- models[[x]]
  
  eta <- mod$B
  se_eta <- mod$B.se
  
  data.frame(
    model = x,
    group = c("0", "1"),
    probability = plogis(eta),
    lower = plogis(eta - 1.96 * se_eta),
    upper = plogis(eta + 1.96 * se_eta)
  )
  
}) %>%
  bind_rows()

row.names(prob_results)<-NULL

prob_results

prob_results <- prob_results %>%
  mutate_at(vars(model, group),as.factor) %>%
  mutate_at(vars(probability, lower, upper),as.numeric)

write.csv(prob_results, file="PATH/prob_results.csv", row.names=FALSE)
prob_results<-read.csv(file="PATH/prob_results.csv")

custom_colors <- c("0" = "#EE9B00",      
                   "1" = "#005F73") 

comp_analysis<-ggplot()+
  geom_point(data=prob_results, aes(x=model, y=probability, color=group), position=position_dodge(0.5))+
  geom_errorbar(data=prob_results, aes(x=model, ymin=lower, ymax=upper, color=group), 
                width=0.2, position=position_dodge(0.5))+
  scale_color_manual(values = custom_colors, name = "", breaks=c("0", "1"), labels = c("Absent", "Present"))+
  theme_bw()+
  theme(axis.title.x = element_text(face="bold"), axis.title.y = element_text(face="bold"), 
        legend.title=element_text(face="bold"), text = element_text(family = "Sans", size=8),
        panel.grid.major = element_blank(), panel.grid.minor = element_blank(),
        axis.text.x = element_text(angle = 20, hjust = 1))+
  scale_x_discrete(name="Defensive Trait", labels = c("Aposematism", "Crypsis", "Eyespots", "Hair", "Spine"))+
  scale_y_continuous(name="Probability of UV Fluorescence", limit = c(0,1))

ggsave("PATH/comp_analysis.svg", units = "mm",
       plot = comp_analysis, device = "svg", width = 90, height = 60)

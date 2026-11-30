library(lme4)
library(dplyr)
library(lmerTest)
library(ggplot2)
library(readxl)

exp_data <- read_excel("PATH/caterpillar.xlsx")

exp_data$tree<- as.factor(exp_data$tree)
exp_data$dayfac<- as.factor(exp_data$day)
exp_data$morph<- as.factor(exp_data$morph)

model_se <- glmer(pecked ~ -1+ morph + day +  tree + (1|dayfac), data=exp_data, binomial)

cf <- summary(model_se)$coefficients
cf <- data.frame(cf)

#Creating plogis estimates from cf dataframe
control <- plogis(cf[1,1])
solid <- plogis(cf[2,1])
stripe <- plogis(cf[3,1])

#Creating plogis standard errors from cf dataframe
control_uppr <- plogis(cf[1,1]+cf[1,2])
control_lwr <- plogis(cf[1,1]-cf[1,2])

solid_upr <- plogis(cf[2,1]+cf[2,2])
solid_lwr <- plogis(cf[2,1]-cf[2,2])

stripe_upr <- plogis(cf[3,1]+cf[3,2])
stripe_lwr <- plogis(cf[3,1]-cf[3,2])

points <- data.frame(morph=c(1,2,3),
                     pecked=c(control,solid,stripe),
                     upper=c(control_uppr,solid_upr,stripe_upr),
                     lower=c(control_lwr,solid_lwr,stripe_lwr))

#load dataframe
exp_model <- read_excel("PATH/exp_model.xlsx")
exp_model <- exp_model %>%
  mutate_at(vars(term),as.factor)

custom_colors <- c("stripe" = "cyan3",      
                   "solid" = "cyan3",  
                   "control" = "palegreen4") 

#alternative colour magenta2

exp_plot<-ggplot()+
  geom_point(data=exp_model, aes(x=term, y=estimate, color=term))+
  geom_errorbar(data=exp_model, aes(x=term, ymin=lwr, ymax=uppr, color=term), width=0.1)+
  geom_point(data=exp_data, aes(x=morph, y=pecked, color=morph), 
             position=position_jitter(height = 0.02, width = 0.3),
             size=1)+
  scale_color_manual(values = custom_colors)+
  theme_bw()+
  theme(axis.title.x = element_text(face="bold"), axis.title.y = element_text(face="bold"), 
        legend.title=element_text(face="bold"), text = element_text(family = "Sans", size=8),
        panel.grid.major = element_blank(), panel.grid.minor = element_blank(),
        axis.text.x = element_text(angle = 20, hjust = 1), legend.position = "none")+
  scale_x_discrete(name="Model Treatment", labels = c("Control", "Solid UV Fluor.", "Striped UV Fluor."))+
  scale_y_continuous(name="Attack Probability", limit = c(-0.1,1.1), breaks=seq(0, 1, 0.2))

ggsave("PATH/exp_plot.svg", units = "mm",
       plot = exp_plot, device = "svg", width = 65, height = 60)

#combined plot if desired
results_figure<-ggarrange(exp_plot, 
                          comp_analysis,
                          labels = c("a", "b"),
                          nrow=1, ncol=2,
                          legend = "right",
                          align = "hv",
                          widths = c(1, 1))

ggsave("FILE PATH/hosts_and_species_overall.svg", units = "mm",
       plot = hosts_and_species_overall, device = "svg", width = 90, height = 100)

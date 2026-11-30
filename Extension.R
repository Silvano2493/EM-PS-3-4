library(modelsummary)

library(wooldridge)
beauty <- beauty

#extended regression model
model_extended <- lm(lwage ~ belavg * service * female + abvavg * service * female + educ + exper + expersq + union + goodhlth + black + married + bigcity + smllcity + south, data = beauty)


#keep just the triple interaction term
cm <- c(
  "belavg:service:female" = "Belavg × Service × Female",
  "service:female:abvavg" = "Abvavg × Service × Female"
)


#create table with only triple-interaction estimates
modelsummary(
  list("ln wage" = model_extended),
  coef_map = cm,
  vcov = "HC1",
  stars = c("*" = 0.1, "**" = 0.05, "***" = 0.01),
  gof_map = c("nobs", "r.squared", "adj.r.squared"),
  title = "Triple-Interaction Estimates: Looks, Service Sector, and Gender",
)

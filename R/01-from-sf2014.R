#----------------------------------------------------------------------------------------------------#
rm(list = ls())

#library(R2jags)
#library(rjags)
library(foreign)

#----------------------------------------------------------------------------------------------------#
# CIRI Physint data  1981-2010
ciri <- read.csv("SchnakenberFarissReplicationFiles/data/CIRI_physint_data20120401.csv", na.strings=c(-999, -66, -77))
year.start <- 1981

summary(ciri$YEAR)

#----------------------------------------------------------------------------------------------------#
# the CIRI data contains full country-year panels for several countries that the Correlates of War 
# dataset code as single instances; therefore, the following code removes some redundant observations 
# based on the duplicated numeric code from the correlates of war dataset
#----------------------------------------------------------------------------------------------------#
#
# remove the following CIRI country-YEARs to conform with the correlates of war ccode for the inclusion of other datasets:
ciri <- subset(ciri, ciri$CIRI !=530 | ciri$YEAR>=1992) # removes Russia country-YEARs where the CIRI code=530 and where the YEAR<=1991; i.e., all other country-YEARs
ciri <- subset(ciri, ciri$CIRI !=590 | ciri$YEAR<=1991) # removes Soviet Union country-YEARs where the CIRI code=590 and where the YEAR>=1992; i.e., keeps all other country-YEARs
ciri <- subset(ciri, ciri$CIRI !=560 | ciri$YEAR>=2006) # removes Serbia country-YEARs where the CIRI code=689 and where the YEAR>=1992; i.e., keeps all other country-YEARs
ciri <- subset(ciri, ciri$CIRI !=458 | ciri$YEAR>=2006) # removes Montenagro country-YEARs where the CIRI code=689 and where the YEAR>=1992; i.e., keeps all other country-YEARs
ciri <- subset(ciri, ciri$CIRI !=689 | ciri$YEAR<=1991) # removes Yugoslavia country-YEARs where the CIRI code=689 and where the YEAR>=1992; i.e., keeps all other country-YEARs
ciri <- subset(ciri, ciri$CIRI !=563 | ciri$YEAR>=1992 & ciri$YEAR<=1999 | ciri$YEAR>=2003 & ciri$YEAR<=2006) # Serbia and Montenagro country-YEARs where the CIRI code=563 and YEAR <=1991 and YEAR >=2000 and YEAR <=2002 and YEAR >= 2006
ciri <- subset(ciri, ciri$CIRI !=692 | ciri$YEAR>=2000 & ciri$YEAR<=2002) # Yugoslavia, Federal Republic country-YEARs where the CIRI code=692 and where YEAR<=1999 and YEAR>=2003


# add the following correlates of war ccodes for the inclusion of other datasets:
n <- nrow(ciri)
t <- 1
p <- 1

while(t <= n){
  if(ciri$CIRI[t]==458 && ciri$YEAR[t]>=2006)
  {ciri$COW[t] <- 341
  t <- t + 1}
  else if(ciri$CIRI[t]==560 && ciri$YEAR[t]>=2006)
  {ciri$COW[t] <-345
  t <- t + 1} 
  else if(ciri$CIRI[t]==563 && ciri$YEAR[t]==2005)
  {ciri$COW[t] <-345
  t <- t + 1} 
  else
    t <- t + 1
}

rm(t)
rm(p)
#----------------------------------------------------------------------------------------------------#


#----------------------------------------------------------------------------------------------------#
# DISAP KILL    POLPRIS TORT
#----------------------------------------------------------------------------------------------------#
data <- ciri
rm(ciri)

#data <- na.omit(subset(data, select=c(CTRY, YEAR, CIRI, COW, DISAP, KILL, POLPRIS, TORT)))
data <- subset(data, !is.na(DISAP) | !is.na(KILL) | !is.na(POLPRIS) | !is.na(TORT))
n <- nrow(data)
n

data <- subset(data, !is.na(data$COW))
n <- nrow(data)
n

summary(data)

summary(data)

readr::write_csv(data, "output/recoded-data.csv")
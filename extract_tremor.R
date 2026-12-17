require("signal")

bandpass_filter <- function(x, fs, lf, uf, order = 4) {
  wn <- c(lf, uf) / (fs / 2)  # Normalize frequencies
  bf <- butter(order, wn, type = "pass")
  filtfilt(bf, x)  # Zero-phase filtering
}

detrend <- function(signal) {
  t <- seq_along(signal)
  residuals(lm(signal ~ t))
}

normlength <- function(x,y,z){
  d = sqrt(  (x - mean(x, na.rm = TRUE))^2
           + (y - mean(y, na.rm = TRUE))^2
           + (z - mean(z, na.rm = TRUE))^2
          )
 return(d)
}

normrms <- function(x,y,z){
  avg = mean(   (x - mean(x, na.rm = TRUE))^2
              + (y - mean(y, na.rm = TRUE))^2
              + (z - mean(z, na.rm = TRUE))^2
            )
  rms = sqrt(avg)
 return(rms)
}

firstcomp <- function(x, y, z) {
  data_matrix <- cbind(x, y, z)
  data_matrix <- na.omit(data_matrix)
  centered_data <- scale(data_matrix, center = TRUE, scale = FALSE)
  cov_matrix <- cov(centered_data)
  eig <- eigen(cov_matrix)
  first_pc <- eig$vectors[, 1]
  first_pc <- centered_data %*% first_pc
 return(as.numeric(first_pc))
}



calc.tremor <- function(fname, fwin = c(4,7)) {
# function for calculating resting tremor
  df = read.csv(fname, header = TRUE)
  df = df[16:nrow(df),] # remove init phase of device
  samp.freq <- 1/mean(diff(df$time))
  N <- length(df$time)

  lf <- 4   # Lower bandpass frequency
  uf <- 7  # Upper bandpass frequency

#  vars <- c("x", "y", "z", "gx", "gy", "gz")
  vars <- c("x", "y", "z")

  # Apply detrending and bandpass filtering
  df <- as.data.frame(lapply(vars, function(var) {
    raw <- df[[var]]
    detrended <- detrend(raw)
    bandpass_filter(detrended, samp.freq, lf, uf)
  }))
  names(df) <- paste0(vars) # rename columns


  # dvs from accelerometer
  rms  = with(df, normrms(x,y,z))
  df$d = with(df, normlength(x,y,z))
  fk <- fft(df$d)
  freq <- (1:(length(fk)))*samp.freq/(2*length(fk))
  amp <- Mod(fk)
  #pha <- Arg(fk) 
  meanamp = mean(amp[freq >= fwin[1] & freq <= fwin[2]], na.rm = TRUE)

  ## # dvs from gyroscope
  ## gpc1 = firstcomp(df$gx, df$gy, df$gz)
  ## gpwr = mean(gpc1^2)
  ## fk <- fft(gpc1)
  ## gfreq <- (1:(length(fk)))*samp.freq/(2*length(fk))
  ## gamp <- Mod(fk)
  ## #pha <- Arg(fk) 
  ## gmeanamp = mean(gamp[gfreq >= fwin[1] & gfreq <= fwin[2]], na.rm = TRUE)

  # get trial info
  mA   = substr(fname,gregexpr("mA",  fname)[[1]][1]-3,gregexpr("mA" ,fname)[[1]][1]-1)
  cond = substr(fname,gregexpr("mA",  fname)[[1]][1]+3,gregexpr("mA" ,fname)[[1]][1]+4)
  sub  = substr(fname,gregexpr("data",fname)[[1]][1]+5,gregexpr("stn",fname)[[1]][1]-2)
  side = substr(fname,gregexpr("stn" ,fname)[[1]][1]+3,gregexpr("stn",fname)[[1]][1]+3)
  contact = substr(fname,gregexpr("stn" ,fname)[[1]][1]+6,gregexpr("stn",fname)[[1]][1]+7)
  contact = gsub("_","",contact)
  sub = gsub("resting_trials/","",sub)
  

  # organize ouptut
#  return(data.frame(sub, mA = mA, cond = cond, side = side, contact = contact
#                   ,meanamp = meanamp, rms = rms, gmeanamp, gpwr))
 
   return(data.frame(sub, mA = mA, cond = cond, side = side, contact = contact
                   ,meanamp = meanamp, rms = rms))


}

showfirstline <- function(file) {
    df = read.csv(file, header = TRUE)
    print(names(df))
}



files = system("find ../data/resting_trials -iname '*.csv'", intern = TRUE)
df = lapply(files,calc.tremor)
ddf = do.call(rbind,df)

lookup = c(
"list of sub IDs"
)

replace = c(1:24)

ddf$subnum = replace[match(ddf$sub, lookup)]


write.csv(ddf, "tremor.csv")
dfr = subset(ddf, cond == "re")
dfr$AMP = as.numeric(as.character(dfr$mA))
dfr$AMP[is.na(dfr$AMP)] = 0

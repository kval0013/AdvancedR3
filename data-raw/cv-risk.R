## code to prepare `cv-risk` dataset goes here

usethis::use_data(cv-risk, overwrite = TRUE)

cv_risk_path <- here::here("data", "cv-risk.csv")
if (!fs::file_exists(cv_risk_path)) {
  download.file(
    "https://r-cubed-advanced.rostools.org/data/cv-risk.csv",
    destfile = cv_risk_path,
    # For in Windows users.
    mode = "wb"
  )
}
cv_risk <- readr::read_csv(here::here("data/cv-risk.csv"))

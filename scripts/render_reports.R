# Run from the repository root: Rscript scripts/render_reports.R
# Replace this vector with usernames from your prepared data.
library(purrr)

# Test users
#users <- c("jesper", "imitation", "greg_l")

# all users
users <- c("adam_m", "alexcornetto", "ben.collins", "bennybradd", "beth_gripps", "councillor_lawman",
  "david", "elias", "fast_tracker", "flint", "fremchen", "grace", "greg_l", "grumphicks",
  "hcd199", "imitation", "inkwisitive", "james", "jesper", "jilly", "john", "johnjutt37",
  "josh", "lucy", "madi", "mark", "martin_giles", "marya", "mat", "mbce493", "mentaljargon",
  "mr_meow_meow", "oscar", "paul", "rossi", "sephfromabove", "skwiggo", "smabby",
  "snappy", "steve", "streetspirit76", "syduck", "tiresias", "vaughanography")


# Output directory
output_dir <- "docs"
dir.create(
  output_dir,
  recursive = TRUE,
  showWarnings = FALSE
)
# Render reports
walk(users, function(user) {
  output_file <- paste0(user, ".html")
  message("Rendering report for: ", user)
  # Render the Quarto document
  quarto::quarto_render(
    input = "music_2026.qmd",
    output_file = output_file,
    execute_params = list(
      username = user,
      year = 2026
    )
  )
  # Move the generated HTML to the publishing directory
  file.copy(
    from = output_file,
    to = file.path(output_dir, output_file),
    overwrite = TRUE
  )
  message("Completed: ", user)
})










#
# stopifnot(file.exists("music_2026.qmd"))
# dir.create("docs/music-2026", recursive = TRUE, showWarnings = FALSE)
#
# slug <- function(x) {
#   x <- iconv(x, to = "ASCII//TRANSLIT", sub = "")
#   x <- tolower(gsub("[^a-zA-Z0-9]+", "-", x))
#   gsub("(^-+|-+$)", "", x)
# }
#
# filenames <- paste0(vapply(users, slug, character(1)), ".html")
# if (any(!nzchar(vapply(users, slug, character(1)))) || anyDuplicated(filenames)) {
#   stop("Usernames produce empty or duplicate filenames. Use stable unique user IDs instead.")
# }
#
# for (i in seq_along(users)) {
#   username <- users[[i]]
#   message("Rendering ", username, " -> ", filenames[[i]])
#   args <- c("render", "music_2026.qmd",
#             "--to", "revealjs",
#             "--output", filenames[[i]],
#             "--output-dir", "docs/music-2026",
#             "-P", paste0("username:", username),
#             "-P", "year:2026")
#   status <- system2("quarto", args = args)
#   if (!identical(status, 0L)) stop("Quarto render failed for ", username)
# }
# message("All reports rendered.")

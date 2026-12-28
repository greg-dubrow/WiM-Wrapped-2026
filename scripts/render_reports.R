# Run from the repository root: Rscript scripts/render_reports.R
# Replace this vector with usernames from your prepared data.
users <- c("Steve", "John", "Anna")

stopifnot(file.exists("music_2026.qmd"))
dir.create("docs/music-2026", recursive = TRUE, showWarnings = FALSE)

slug <- function(x) {
  x <- iconv(x, to = "ASCII//TRANSLIT", sub = "")
  x <- tolower(gsub("[^a-zA-Z0-9]+", "-", x))
  gsub("(^-+|-+$)", "", x)
}

filenames <- paste0(vapply(users, slug, character(1)), ".html")
if (any(!nzchar(vapply(users, slug, character(1)))) || anyDuplicated(filenames)) {
  stop("Usernames produce empty or duplicate filenames. Use stable unique user IDs instead.")
}

for (i in seq_along(users)) {
  username <- users[[i]]
  message("Rendering ", username, " -> ", filenames[[i]])
  args <- c("render", "music_2026.qmd",
            "--to", "revealjs",
            "--output", filenames[[i]],
            "--output-dir", "docs/music-2026",
            "-P", paste0("username:", username),
            "-P", "year:2026")
  status <- system2("quarto", args = args)
  if (!identical(status, 0L)) stop("Quarto render failed for ", username)
}
message("All reports rendered.")

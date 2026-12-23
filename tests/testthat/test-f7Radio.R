library(shinytest2)

test_that("radio works as expected", {
  # Don't run these tests on the CRAN build servers
  skip_on_cran()
  shiny_app_path <-
    system.file("examples/radio/app.R", package = "shinyMobile")
  app <- AppDriver$new(
    shiny_app_path,
    name = "radio-app"
  )
  app$expect_values(input = c("radio", "radio2"), output = c("res", "res2"))
  app$click(selector = "#update")
  app$wait_for_idle(3000)
  app$expect_values(input = c("radio", "radio2"), output = c("res", "res2"))
})

test_that("radio tag uses choice names as labels when provided", {
  radio_unnamed <- f7Radio(
    inputId = "radio",
    label = "Choose a fruit:",
    choices = c("banana", "apple", "peach"),
    selected = "apple"
  )
  expect_s3_class(radio_unnamed, "shiny.tag.list")
  inputs_unnamed <- htmltools::tagQuery(radio_unnamed[[2]])$
    find("input")$
    selectedTags()
  titles_unnamed <- htmltools::tagQuery(radio_unnamed[[2]])$
    find(".item-title")$
    selectedTags()
  expect_identical(
    vapply(inputs_unnamed, function(x) x$attribs$value, character(1), USE.NAMES = FALSE),
    c("banana", "apple", "peach")
  )
  expect_identical(
    vapply(titles_unnamed, function(x) x$children[[1]], character(1), USE.NAMES = FALSE),
    c("banana", "apple", "peach")
  )

  radio_named <- f7Radio(
    inputId = "radio_named",
    label = "Choose a fruit:",
    choices = c("Banana" = "banana", "Apple" = "apple", "Peach" = "peach"),
    selected = "apple"
  )
  inputs_named <- htmltools::tagQuery(radio_named[[2]])$
    find("input")$
    selectedTags()
  titles_named <- htmltools::tagQuery(radio_named[[2]])$
    find(".item-title")$
    selectedTags()
  expect_identical(
    vapply(inputs_named, function(x) x$attribs$value, character(1), USE.NAMES = FALSE),
    c("banana", "apple", "peach")
  )
  expect_identical(
    vapply(titles_named, function(x) x$children[[1]], character(1), USE.NAMES = FALSE),
    c("Banana", "Apple", "Peach")
  )
  expect_true("checked" %in% names(inputs_named[[2]]$attribs))

  radio_partial <- f7Radio(
    inputId = "radio_partial",
    label = "Choose a fruit:",
    choices = c("Banana" = "banana", "apple", "Peach" = "peach")
  )
  inputs_partial <- htmltools::tagQuery(radio_partial[[2]])$
    find("input")$
    selectedTags()
  titles_partial <- htmltools::tagQuery(radio_partial[[2]])$
    find(".item-title")$
    selectedTags()
  expect_identical(
    vapply(inputs_partial, function(x) x$attribs$value, character(1), USE.NAMES = FALSE),
    c("banana", "apple", "peach")
  )
  expect_identical(
    vapply(titles_partial, function(x) x$children[[1]], character(1), USE.NAMES = FALSE),
    c("Banana", "apple", "Peach")
  )

  radio_list <- f7Radio(
    inputId = "radio_list",
    label = "Choose a fruit:",
    choices = list("Banana" = "banana", "Apple" = "apple")
  )
  inputs_list <- htmltools::tagQuery(radio_list[[2]])$
    find("input")$
    selectedTags()
  titles_list <- htmltools::tagQuery(radio_list[[2]])$
    find(".item-title")$
    selectedTags()
  expect_identical(
    vapply(inputs_list, function(x) x$attribs$value, character(1), USE.NAMES = FALSE),
    c("banana", "apple")
  )
  expect_identical(
    vapply(titles_list, function(x) x$children[[1]], character(1), USE.NAMES = FALSE),
    c("Banana", "Apple")
  )

  radio_na_name <- f7Radio(
    inputId = "radio_na_name",
    label = "Choose a fruit:",
    choices = stats::setNames(c("banana", "apple"), c("Banana", NA_character_))
  )
  titles_na_name <- htmltools::tagQuery(radio_na_name[[2]])$
    find(".item-title")$
    selectedTags()
  expect_identical(
    vapply(titles_na_name, function(x) x$children[[1]], character(1), USE.NAMES = FALSE),
    c("Banana", "apple")
  )
})

test_that("updateF7Radio uses choice names as labels when provided", {
  session <- as.environment(list(
    sendInputMessage = function(inputId, message) {
      session$lastInputMessage <- list(id = inputId, message = message)
    }
  ))

  updateF7Radio(
    inputId = "radio_named",
    choices = c("Banana" = "banana", "Apple" = "apple"),
    session = session
  )

  expect_identical(session$lastInputMessage$id, "radio_named")
  expect_identical(session$lastInputMessage$message$value, "banana")
  expect_true(
    grepl('value="banana"', session$lastInputMessage$message$options, fixed = TRUE)
  )
  expect_true(
    grepl(
      '<div class="item-title">Banana</div>',
      session$lastInputMessage$message$options,
      fixed = TRUE
    )
  )
  expect_true(
    grepl('value="apple"', session$lastInputMessage$message$options, fixed = TRUE)
  )
  expect_true(
    grepl(
      '<div class="item-title">Apple</div>',
      session$lastInputMessage$message$options,
      fixed = TRUE
    )
  )
})

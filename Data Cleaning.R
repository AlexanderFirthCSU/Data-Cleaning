#working directory, libraries and bringing in data


setwd("D:/Main/Work/DadRlist")
library(readxl)
library(dplyr)
library(babynames)

contacts <- read.csv("contacts1.csv")
contacts <- read.csv("contacts2.csv")

connections <- read.csv("Connections.csv")

#sort into contacts with complete names partial names and missing names

complete_names <- contacts[
  !is.na(contacts$First) & contacts$First != "" &
    !is.na(contacts$Last) & contacts$Last != "",
]

missing_names <- contacts[
  (is.na(contacts$First) | contacts$First == "") &
    (is.na(contacts$Last) | contacts$Last == ""),
]

partial_names <- contacts[
  xor(
    !is.na(contacts$First) & contacts$First != "",
    !is.na(contacts$Last) & contacts$Last != ""
  ),
]


#exclude names with disqualifying features and put them in their own set


invalid_complete_names <- complete_names[
  !grepl("^[A-Za-z'-]+$", complete_names$First) |
    !grepl("^[A-Za-z'-]+$", complete_names$Last),
]


invalid_partial_names <- partial_names[
  (!is.na(partial_names$First) & partial_names$First != "" &
     !grepl("^[A-Za-z'-]+$", partial_names$First)) |
    (!is.na(partial_names$Last) & partial_names$Last != "" &
       !grepl("^[A-Za-z'-]+$", partial_names$Last)),
]


complete_names <- complete_names[
  grepl("^[A-Za-z'-]+$", complete_names$First) &
    grepl("^[A-Za-z'-]+$", complete_names$Last),
]

partial_names <- partial_names[
  ((is.na(partial_names$First) | partial_names$First == "") |
     grepl("^[A-Za-z'-]+$", partial_names$First)) &
    ((is.na(partial_names$Last) | partial_names$Last == "") |
       grepl("^[A-Za-z'-]+$", partial_names$Last)),
]


#create a list of common names and compare list of names with common names to dq non names


known_first_names <- toupper(unique(babynames$name))

suspect_names <- complete_names[
  !(toupper(complete_names$First) %in% known_first_names),
]

complete_names <- complete_names[
  toupper(complete_names$First) %in% known_first_names,
]

#check emails for common names to add to name data set

known_names <- babynames |>
  subset(n > 1000) |>
  unique() |>
  (\(x) tolower(x$name))()

email_name_matches <- rbind(missing_names, partial_names)

email_name_matches$First <- sapply(
  tolower(email_name_matches$Email),
  function(email) {
    parts <- unlist(strsplit(gsub("[^a-z]", " ", email), "\\s+"))
    match <- intersect(parts, known_names)
    if(length(match) > 0) match[1] else NA
  }
)

email_name_matches <- email_name_matches[!is.na(email_name_matches$First), ]

#remove found names in emails from non complete datasets

missing_names <- missing_names[
  !(missing_names$Email %in% email_name_matches$Email),
]

partial_names <- partial_names[
  !(partial_names$Email %in% email_name_matches$Email),
]


#combine datasets

complete_names <- rbind(
  complete_names,
  email_name_matches
)


manual_inspect <- rbind(
  suspect_names,
  invalid_complete_names,
  invalid_partial_names,
  partial_names
)

#clean up connections

connections$First <- gsub("[^A-Za-z.,' -]", "", connections$First)
connections$Last  <- gsub("[^A-Za-z.,' -]", "", connections$Last)

connections$First <- trimws(connections$First)
connections$Last  <- trimws(connections$Last)



connections <- connections[
  !(
    (is.na(connections$First) | trimws(connections$First) == "") &
      (is.na(connections$Last) | trimws(connections$Last) == "")
  ),
]



#find matching names from linkedin and email list ignoring capitalization

complete_names$First_upper <- toupper(trimws(complete_names$First))
complete_names$Last_upper  <- toupper(trimws(complete_names$Last))

connections$First_upper <- toupper(trimws(connections$First))
connections$Last_upper  <- toupper(trimws(connections$Last))

matching_names <- merge(
  complete_names,
  connections,
  by = c("First_upper", "Last_upper")
)

#note this makes extra columns but as i am finishing up with this code and it only takes like 3 clicks to do it manually i will just delete these columns after exporting myself


#people only on linkedin

complete_keys <- paste(
  toupper(trimws(complete_names$First)),
  toupper(trimws(complete_names$Last))
)

linkedin_only <- connections[
  !(paste(
    toupper(trimws(connections$First)),
    toupper(trimws(connections$Last))
  ) %in% complete_keys),
]


#make data set without the linkedin connection

not_connected_on_linkedin <- complete_names[
  !(paste(toupper(trimws(complete_names$First)),
          toupper(trimws(complete_names$Last))) %in%
      paste(toupper(trimws(matching_names$First)),
            toupper(trimws(matching_names$Last)))),
]


#export to csv all relevant data

write.csv(
  not_connected_on_linkedin,
  "not_connected_on_linkedin.csv",
  row.names = FALSE
)

write.csv(
  matching_names,
  "matching_names.csv",
  row.names = FALSE
)

write.csv(
  manual_inspect,
  "manual_inspect.csv",
  row.names = FALSE
)

write.csv(
  missing_names,
  "missing_names.csv",
  row.names = FALSE
)

write.csv(
  linkedin_only,
  "linkedin_only.csv",
  row.names = FALSE
)

gmail_sort <- read.csv("missing_names.csv")


#after exporting i realized i could further simplify some of the lists


# List of common personal email domains
personal_domains <- c(
  "gmail.com", "yahoo.com", "hotmail.com", "outlook.com",
  "icloud.com", "me.com", "mac.com", "aol.com",
  "live.com", "msn.com", "proton.me", "protonmail.com",
  "gmx.com", "mail.com", "zoho.com", "yandex.com", "comcast.net", "effem.com",
  "feeltheadvantage.com", "olympic.org", "royalcanin.com"
  
)

# Extract the domain from each email
gmail_sort <- gmail_sort %>%
  mutate(
    domain = str_to_lower(str_extract(Email, "(?<=@).*")),
    email_type = if_else(domain %in% personal_domains,
                         "Personal",
                         "Other")
  )

# Create separate datasets
personal_emails <- gmail_sort %>%
  filter(email_type == "Personal")

other_emails <- gmail_sort %>%
  filter(email_type == "Other")


write.csv(personal_emails, "personal_emails.csv", row.names = FALSE)
write.csv(other_emails, "other_emails.csv", row.names = FALSE)



#after doing a manual inspection of the emails to check for outliers i recombined everything as a new email list


data <- read.csv("linkedin_only.csv")


data <- data %>%
  filter(!is.na(Email) & Email != "")



combine1 <- read.csv("personal_emails.csv")
combine2 <- read.csv("not_connected_on_linkedin.csv")
combine3 <- read.csv("matching_names.csv")



combined_data <- bind_rows(data, combine1, combine2, combine3)



write.csv(combined_data, "Email_List_Cleaned.csv", row.names = FALSE)










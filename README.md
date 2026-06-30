# Data-Cleaning
I was tasked with taking an email list and a LinkedIn connections list, finding common emails/names, and removing unwanted emails (an unwanted email would be something like a business email for a store or a noreply email)


I utilized R for this task, as the lists were separated into 3 files: 2 from the email list and 1 from LinkedIn

when I first opened and looked at the data, I realized it was going to be much more difficult than I initially thought

each Excel file had 3 columns: first name, last name, and email

the LinkedIn list was mostly first and last names with a few emails in it 

the email list was a lot more challenging; there were 
  -wanted addresses with first and last names
  -unwanted addresses with first and last names
  -wanted addresses with either a first or last name
  -unwanted addresses with either a first or last name
  -wanted addresses with no first or last 
  -unwanted addresses with no first or last


My process was breaking the lists down into more manageable chunks and finding commonalities I could remove emails from

In the end, I got the list down from arround 4000 emails to 3200 emails, with a rough estimate of 00.1% of the remaining emails being potentially unwanted (couldn't see any obviously unwanted emails in a manual scroll through), and I found a few hundred emails in common between the lists. 

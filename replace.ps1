$content = Get-Content -Path 'e:\login\lib\HomeScreens\event_data_page.dart' -Raw
$content = $content -replace 'VenueDataPage', 'EventDataPage'
$content = $content -replace 'venueName', 'eventName'
$content = $content -replace 'venue_data_page\.dart', 'event_data_page.dart'
$content = $content -replace 'venue details', 'event details'
$content = $content -replace 'Venue Details', 'Event Details'
Set-Content -Path 'e:\login\lib\HomeScreens\event_data_page.dart' -Value $content

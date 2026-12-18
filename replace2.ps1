Copy-Item -Path 'e:\login\lib\VenueScreens\venue_data_page.dart' -Destination 'e:\login\lib\HomeScreens\event_data_page.dart' -Force
$c = [System.IO.File]::ReadAllText('e:\login\lib\HomeScreens\event_data_page.dart')
$c = $c.Replace('VenueDataPage', 'EventDataPage').Replace('venueName', 'eventName').Replace('venue_data_page.dart', 'event_data_page.dart').Replace('venue details', 'event details').Replace('Venue Details', 'Event Details')
[System.IO.File]::WriteAllText('e:\login\lib\HomeScreens\event_data_page.dart', $c)

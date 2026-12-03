local station = {
    greeting = {
        text = "Welcome to the station. Need anything?",
        choices = {
            { label = "How do I start my shift?", nextNode = "duty" },
            { label = "Where can I get my gear?", nextNode = "gear" },
            { label = "See you around.", nextNode = "goodbye" },
        },
    },
    offDuty = {
        text = "Check in for your shift before using police equipment.",
        choices = { { label = "Where do I start my shift?", nextNode = "duty" } },
    },
    duty = {
        text = "Check in with Sergeant Reed to start your shift.",
        waypoint = "reed",
        waypointLabel = "Shift supervisor",
        waypointTrail = true,
        choices = { { label = "Thanks.", nextNode = "goodbye" } },
    },
    gear = {
        text = "Carter runs the gear locker. Follow the arrow and talk to him to choose your gear.",
        waypoint = "carter",
        waypointTrail = true,
        choices = { { label = "Thanks. I have another question.", nextNode = "greeting" } },
    },
    goodbye = { text = "See you around. I'll be here if you need me." },
}

local locker = table.clone(station)
locker.greeting = {
    text = "Need to gear up? The locker is right here.",
    choices = {
        { label = "Open the gear locker.", nextNode = "gear" },
        { label = "See you around.", nextNode = "goodbye" },
    },
}
locker.gear = { text = "Pick the gear you need.", opensLocker = true }

local supervisor = {
    greeting = {
        text = "Ready to go on duty?",
        choices = { { label = "Start my shift.", action = "startShift" } },
    },
    active = {
        text = "You're on duty. Check in with Bennett for the entrance call.",
        waypoint = "bennett",
        waypointLabel = "First call",
        choices = { { label = "End my shift.", action = "endShift" } },
    },
    available = {
        text = "Your entrance check is complete. You're available for dispatch.",
        choices = { { label = "End my shift.", action = "endShift" } },
    },
    unavailable = {
        text = "I can't start your shift while equipment or dispatch is unavailable.",
        choices = { { label = "Try again.", action = "startShift" } },
    },
    ended = { text = "You're off duty. Your duty weapon has been returned." },
}

local armory = {
    greeting = {
        text = "Welcome to the armory.",
        opensArmory = true,
    },
}

local entrance = table.clone(station)
entrance.assigned = {
    text = "Dispatch sent you for the entrance check. The doors are clear and the station is open. Radio it in when you're ready.",
    choices = { { label = "Report the entrance clear.", action = "completeCheck" } },
}
entrance.complete = { text = "Dispatch copies. Entrance clear. You're available for another call." }

return {
    jonas = { speaker = "Jonas", start = "greeting", nodes = station },
    carter = { speaker = "Carter", start = "greeting", nodes = locker },
    reed = { speaker = "Sergeant Reed", start = "greeting", nodes = supervisor },
    bennett = { speaker = "Bennett", start = "greeting", nodes = entrance },
    armory = { speaker = "Morgan", start = "greeting", nodes = armory },
}

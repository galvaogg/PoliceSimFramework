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
        text = "You have an active call. Check in with Bennett at the entrance.",
        waypoint = "bennett",
        waypointLabel = "First call",
        choices = { { label = "End my shift.", action = "endShift" } },
    },
    activeHideout = {
        text = "You're assigned to the armed suspects call. Follow the waypoint to the hideout.",
        missionWaypoint = "hideout-clear",
        waypointLabel = "Hideout",
        choices = { { label = "End my shift.", action = "endShift" } },
    },
    available = {
        text = "You're on duty. Check in with Dispatcher Hayes for an assignment.",
        waypoint = "dispatch",
        waypointLabel = "Dispatch",
        waypointTrail = true,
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

local dispatch = {
    greeting = {
        text = "We have a report of armed suspects at a hideout. I also have a station entrance check.",
        choices = {
            { label = "Take the armed suspects call.", action = "acceptHideout" },
            { label = "Accept the entrance check.", action = "acceptCheck" },
        },
    },
    assigned = {
        text = "The entrance check is assigned to you. Bennett is waiting at the entrance.",
        waypoint = "bennett",
        waypointLabel = "Entrance check",
    },
    assignedHideout = {
        text = "The hideout is marked. Stop all the suspects to close the call.",
        missionWaypoint = "hideout-clear",
        waypointLabel = "Hideout",
    },
    hideoutUnavailable = {
        text = "The hideout call is unavailable right now.",
        choices = { { label = "Show available calls.", nextNode = "greeting" } },
    },
    unavailable = {
        text = "The entrance check is unavailable right now.",
        choices = { { label = "Try again.", action = "acceptCheck" } },
    },
}

local entrance = {
    greeting = {
        text = "Check in with Dispatcher Hayes for an assignment.",
        waypoint = "dispatch",
        waypointLabel = "Dispatch",
        waypointTrail = true,
    },
    assigned = {
        text = "Dispatch sent you for the entrance check. The doors are clear and the station is open. Radio it in when you're ready.",
        choices = { { label = "Report the entrance clear.", action = "completeCheck" } },
    },
    complete = { text = "Dispatch copies. Entrance clear. You're available for another call." },
}

return {
    jonas = { speaker = "Jonas", start = "greeting", nodes = station },
    carter = { speaker = "Carter", start = "greeting", nodes = locker },
    reed = { speaker = "Sergeant Reed", start = "greeting", nodes = supervisor },
    bennett = { speaker = "Bennett", start = "greeting", nodes = entrance },
    armory = { speaker = "Morgan", start = "greeting", nodes = armory },
    dispatch = { speaker = "Dispatcher Hayes", start = "greeting", nodes = dispatch },
}

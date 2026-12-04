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
        text = "Check in with Dispatcher Hayes to start your shift.",
        waypoint = "dispatch",
        waypointLabel = "Dispatch",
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

local uniform = {
    text = "Equip your patrol uniform at Carter's locker first.",
    waypoint = "carter",
    waypointLabel = "Gear locker",
    waypointTrail = true,
}

local armoryGuide = {
    text = "Collect your duty weapon from Morgan at the armory.",
    waypoint = "armory",
    waypointLabel = "Armory",
    waypointTrail = true,
}

local endShift = { { label = "End my shift.", action = "endShift" } }

local supervisor = {
    greeting = {
        text = "Ready to go on duty?",
        choices = { { label = "Start my shift.", action = "startShift" } },
    },
    active = {
        text = "You're on duty. Follow the assignment on your radio.",
        choices = endShift,
    },
    uniform = table.clone(uniform),
    armory = table.clone(armoryGuide),
    patrol = {
        text = "You're ready to patrol. Stand by for a call from Dispatch.",
        choices = endShift,
    },
    unavailable = {
        text = "I can't start your shift right now.",
        choices = { { label = "Try again.", action = "startShift" } },
    },
    ended = { text = "You're off duty. Your duty weapon has been returned." },
}
supervisor.uniform.choices = endShift
supervisor.armory.choices = endShift

local armory = {
    uniform = uniform,
    greeting = {
        text = "Welcome to the armory.",
        opensArmory = true,
    },
}

local entrance = {
    greeting = {
        text = "Stand by for a call over the radio.",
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
    reed = { speaker = "Sergeant Reed", start = "duty", nodes = station },
    bennett = { speaker = "Bennett", start = "greeting", nodes = entrance },
    armory = { speaker = "Morgan", start = "greeting", nodes = armory },
    dispatch = { speaker = "Dispatcher Hayes", start = "greeting", nodes = supervisor },
}

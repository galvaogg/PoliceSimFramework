local station = {
    greeting = {
        text = "Welcome to the station. Need anything?",
        choices = {
            { label = "How do I start my shift?", nextNode = "duty" },
            { label = "Where can I get my gear?", nextNode = "gear" },
            { label = "See you around.", nextNode = "goodbye" },
        },
    },
    duty = {
        text = "Before heading out on patrol, check in with the shift supervisor. They will brief you on the calls.",
        choices = { { label = "Got it. I have another question.", nextNode = "greeting" } },
    },
    gear = {
        text = "Carter runs the gear locker. Follow the arrow and talk to him to choose your gear.",
        waypoint = "carter",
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

return {
    jonas = { speaker = "Jonas", start = "greeting", nodes = station },
    carter = { speaker = "Carter", start = "greeting", nodes = locker },
    reed = { speaker = "Reed", start = "greeting", nodes = station },
    bennett = { speaker = "Bennett", start = "greeting", nodes = station },
}

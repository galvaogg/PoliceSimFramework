local station = {
    greeting = {
        text = "Welcome to the station. Need anything?",
        choices = {
            { label = "How do I start my shift?", nextNode = "duty" },
            { label = "Where can I see the gear?", nextNode = "gear" },
            { label = "See you around.", nextNode = "goodbye" },
        },
    },
    duty = {
        text = "Before heading out on patrol, check in with the shift supervisor. They will brief you on the calls.",
        choices = { { label = "Got it. I have another question.", nextNode = "greeting" } },
    },
    gear = {
        text = "Head to the gear counter here at the station. You can check the uniforms there before you choose.",
        choices = { { label = "Thanks. I have another question.", nextNode = "greeting" } },
    },
    goodbye = { text = "See you around. I'll be here if you need me." },
}

return {
    jonas = { speaker = "Jonas", start = "greeting", nodes = station },
    carter = { speaker = "Carter", start = "greeting", nodes = station },
    reed = { speaker = "Reed", start = "greeting", nodes = station },
    bennett = { speaker = "Bennett", start = "greeting", nodes = station },
}

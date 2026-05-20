if GetConvar("deep_characters:debug", "0") == "1" then
    CreateThread(function()
        Wait(1000)
        print("^2[deep-characters]^7 server ready")
    end)
end

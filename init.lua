local http_api = minetest.request_http_api()
local API_KEY = "YOUR_GEMINI_API_KEY"
local URL = "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=" .. API_KEY

-- 1. Function to talk to Gemini
local function ask_gemini(player_name, role_name)
    if not http_api then
        minetest.chat_send_player(player_name, "Error: HTTP API not authorized. Check minetest.conf!")
        return
    end

    local payload = {
        system_instruction = {
            parts = {{ text = "You are a Lore Master for an MMORPG. Provide a short, 2-sentence intro and 3 starter items for the chosen role." }}
        },
        contents = {
            { parts = {{ text = "The player chose the role: " .. role_name }} }
        }
    }

    http_api.fetch({
        url = URL,
        method = "POST",
        extra_headers = { "Content-Type: application/json" },
        data = minetest.write_json(payload),
        timeout = 10,
    }, function(res)
        if res.succeeded then
            local response = minetest.parse_json(res.data)
            local text = response.candidates[1].content.parts[1].text
            minetest.chat_send_player(player_name, minetest.colorize("#00FF00", "[Lore Master]: ") .. text)
        else
            minetest.chat_send_player(player_name, "Gemini is busy... try again later.")
        end
    end)
end

-- 2. Create the Role Menu (GUI)
local function show_role_menu(player_name)
    local formspec = "size[5,5]" ..
        "label[1,0.5;Select Your Path:]" ..
        "button_exit[1,1.5;3,1;warrior;Warrior]" ..
        "button_exit[1,2.5;3,1;mage;Mage]" ..
        "button_exit[1,3.5;3,1;thief;Thief]"

    minetest.show_formspec(player_name, "role_system:menu", formspec)
end

-- 3. Handle Button Clicks
minetest.register_on_player_receive_fields(function(player, formname, fields)
    if formname ~= "role_system:menu" then return end
    
    local name = player:get_player_name()
    if fields.warrior then ask_gemini(name, "Warrior")
    elseif fields.mage then ask_gemini(name, "Mage")
    elseif fields.thief then ask_gemini(name, "Thief")
    end
end)

-- 4. The Command
minetest.register_chatcommand("role", {
    description = "Open the Role Selection Menu",
    func = function(name)
        show_role_menu(name)
        return true
    end,
})

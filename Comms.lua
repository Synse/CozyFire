---@class CozyFire
local addon = select(2, ...)

local PREFIX = "CozyFire"

C_ChatInfo.RegisterAddonMessagePrefix(PREFIX)

---Checks that a campfire expiry timestamp is valid
---@param expires any # pin expiration timestamp
---@return boolean
local function IsValidExpiry(expires)
    if type(expires) ~= "number" then return false end
    if expires ~= math.floor(expires) then return false end

    local now = GetServerTime()
    return expires > now and expires <= now + addon.PIN_TTL + 10
end

---Serializes a pin into an addon message payload
---@param pin table # the campfire pin
---@param msgType "CF2"|"CF3" # payload version
---@return string?
local function Serialize(pin, msgType)
    local expires = pin.expires
    if not IsValidExpiry(expires) then return nil end

    local fields = {
        msgType,
        pin.instanceID or "",
        math.floor(pin.x or 0),
        math.floor(pin.y or 0),
        pin.approximateLocation and 1 or 0,
        pin.approximateTime and 1 or 0,
        expires,
        pin.mapID or "",
    }

    if msgType == "CF3" then
        fields[9] = pin.tier
        fields[10] = table.concat(pin.objects or {}, ",")
        fields[11] = pin.violetFlames and 1 or 0
    end

    return table.concat(fields, ":")
end

---Deserializes and validates an incoming addon message payload
---@param text string? # the addon message payload
---@return table? # pin data for AddSharedPin, or nil if invalid
local function Deserialize(text)
    local msgType, rawInstance, rawX, rawY, aLoc, aTime, rawExpires, rawMap, rawTier, rawObjects, rawViolet = strsplit(":", text or "")
    if msgType ~= "CF2" and msgType ~= "CF3" then return nil end

    local instanceID = tonumber(rawInstance)
    local x = tonumber(rawX)
    local y = tonumber(rawY)
    local expires = tonumber(rawExpires)

    if not instanceID or not x or not y then return nil end
    if instanceID < 0 or math.abs(x) > 100000 or math.abs(y) > 100000 then return nil end
    if not IsValidExpiry(expires) then return nil end

    --@debug@
    local mapInfo = C_Map.GetMapInfo((tonumber(rawMap)) or 0)
    if mapInfo then
        local GetMapTypeText = EnumUtil.GenerateNameTranslation(Enum.UIMapType)
        DEFAULT_CHAT_FRAME:AddMessage(("  [%s] |cff6eb2ea%s|r - %s"):format(GetMapTypeText(mapInfo.mapType), mapInfo.name, GetRealZoneText(instanceID)))
    else
        DEFAULT_CHAT_FRAME:AddMessage(("  Unknown or invalid map: %s"):format(rawMap))
    end
    --@end-debug@

    local data = {
        instanceID = instanceID,
        x = x,
        y = y,
        approximateLocation = aLoc == "1",
        approximateTime = aTime == "1",
        expires = expires,
        mapID = tonumber(rawMap),
    }

    if msgType == "CF3" then
        local tier = tonumber(rawTier)
        data.tier = (tier == 2 or tier == 3) and tier or 1

        -- Keep known non-campfire objects, one per profession; CreatePin trims to the tier limit
        local objects, seen = {}, {}
        for code in (rawObjects or ""):gmatch("[^,]+") do
            local object = addon.campObjectsByCode[code]
            local isCampfire = object and object.profession == "Cooking" and object.tier
            if object and not isCampfire and not seen[object.profession] then
                seen[object.profession] = true
                objects[#objects + 1] = code
            end
        end
        data.objects = #objects > 0 and objects or nil

        data.violetFlames = rawViolet == "1"
    end

    return data
end

---Returns the preferred addon message channel for the player's current group
---@return "RAID"|"PARTY"|nil # nil when not in a group
local function GroupChannel()
    if IsInRaid() then
        return "RAID"
    elseif IsInGroup() then
        return "PARTY"
    end
end

---Broadcasts a pin to guild and group channels
---@param pin table # the campfire pin
---@param isUpdate boolean?
function addon.BroadcastPin(pin, isUpdate)
    local cf3 = Serialize(pin, "CF3")
    if not cf3 then return end
    local cf2 = not isUpdate and Serialize(pin, "CF2")

    -- CF2 is still sent for older clients; CF3 goes first so newer clients ignore the CF2 copy as already known
    local function Send(channel)
        C_ChatInfo.SendAddonMessage(PREFIX, cf3, channel)
        addon.PrintDebug("Pin sent to |cff6eb2ea%s|r", channel)
        addon.PrintDebug("  %s", cf3)
        if cf2 then
            C_ChatInfo.SendAddonMessage(PREFIX, cf2, channel)
            addon.PrintDebug("  %s", cf2)
        end
    end

    if IsInGuild() then
        Send("GUILD")
    end

    local group = GroupChannel()
    if group then
        Send(group)
    end
end

---Returns the player's full name, including the last name when set
---@return string
local function PlayerName()
    local firstName, lastName = UnitName("player")
    if lastName and lastName ~= "" then
        return firstName .. " " .. lastName
    end
    return firstName
end

---Checks whether an addon message was sent by the player
---@param sender string? # sender name from CHAT_MSG_ADDON
---@return boolean?
local function IsSelf(sender)
    return sender and Ambiguate(sender, "none") == PlayerName()
end

-- Frame to listen for incoming addon messages
local frame = CreateFrame("Frame")
frame:RegisterEvent("CHAT_MSG_ADDON")
frame:SetScript("OnEvent", function(_, _, prefix, text, channel, sender)
    if prefix ~= PREFIX or IsSelf(sender) then return end
    addon.PrintDebug("Pin from %s (%s): |cff999999%s|r", sender, channel, text)

    local data = Deserialize(text)
    if data then
        addon.pins:AddSharedPin(data)
    else
        addon.PrintDebug("invalid pin")
    end
end)

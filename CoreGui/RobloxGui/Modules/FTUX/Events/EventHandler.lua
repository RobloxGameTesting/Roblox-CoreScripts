local Package = script.Parent.Parent
local PlatformEnum = require(Package.Enums.PlatformEnum)
local VRFTUXEventHandler = require(Package.Events.VR.VRFTUXEventHandler)
local Events = require(Package.Events.Events)

local dict = { [PlatformEnum.QuestVR] = VRFTUXEventHandler }

local EventHandler = {}

function EventHandler.StartEvents(key, key2: number, callback)
	local entry = dict[key]

	local entry2 = Events[key][key2]
	if entry2 then
		for _, v in pairs(entry2) do
			entry.StartEvent(v, callback)
		end
	end
end

function EventHandler.StopEvents(key, key2: number)
	local entry = dict[key]

	local entry2 = Events[key][key2]
	if entry2 then
		for _, v in pairs(entry2) do
			entry.StopEvent(v)
		end
	end
end

return EventHandler
local FriendsCalling = script:FindFirstAncestor("FriendsCalling")

local FFlagFriendsCallingDebugTraceLua = require(FriendsCalling.Flags.FFlagFriendsCallingDebugTraceLua)
local Logger = require(FriendsCalling.Logger)
local logFriendsCallingTelemetry = require(FriendsCalling.Telemetry.logFriendsCallingTelemetry)
local FriendsCallingTelemetryEvent = require(FriendsCalling.Enums.FriendsCallingTelemetryEvent)
local FriendsCallingTelemetryEventType = require(FriendsCalling.Enums.FriendsCallingTelemetryEventType)
local FriendsCallingTelemetrySurface = require(FriendsCalling.Enums.FriendsCallingTelemetrySurface)

local function startCall(p, p2, p3)
	if FFlagFriendsCallingDebugTraceLua then
		logFriendsCallingTelemetry(
			p2,
			FriendsCallingTelemetryEvent.UserStartCall,
			FriendsCallingTelemetryEventType.UserAction,
			nil,
			p3
		)
	end

	local FriendsCallingService = game:GetService("FriendsCallingService")
	local success, result = pcall(function()
		FriendsCallingService:StartCall(p)
	end)
	if not success then
		if FFlagFriendsCallingDebugTraceLua then
			local clone = table.clone(p3)
			clone.error = tostring(result)
			logFriendsCallingTelemetry(
				p2,
				FriendsCallingTelemetryEvent.UserStartCallFailed,
				FriendsCallingTelemetryEventType.Error,
				nil,
				clone
			)
		end
		Logger:debug("FriendsCallingService:StartCall failed: {}", result)
	end
end

return startCall
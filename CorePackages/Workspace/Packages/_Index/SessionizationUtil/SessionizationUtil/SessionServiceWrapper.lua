local SessionizationUtil = script:FindFirstAncestor("SessionizationUtil")
local parent = SessionizationUtil.Parent

local SessionService = game:GetService("SessionService")
local Signal = require(parent.AppCommonLib).Signal

local SessionServiceWrapper = { SessionChangedSignal = Signal.new() }

function SessionServiceWrapper:GetRootSID()
	return SessionService:GetRootSID()
end

function SessionServiceWrapper:SetSession(p, p2, value)
	local sessionTag = SessionService:GetSessionTag(p2)

	SessionService:SetSession(p, p2, value)

	local sessionServiceSessionTag = SessionService:GetSessionTag(p2)

	if sessionServiceSessionTag ~= sessionTag then
		self.SessionChangedSignal:fire(p2, sessionServiceSessionTag)
	end
end

function SessionServiceWrapper:ReplaceSession(p, p2)
	local sessionTag = SessionService:GetSessionTag(p)

	SessionService:ReplaceSession(p, p2)

	local sessionServiceSessionTag = SessionService:GetSessionTag(p)

	if sessionServiceSessionTag ~= sessionTag then
		self.SessionChangedSignal:fire(p, sessionServiceSessionTag)
	end
end

function SessionServiceWrapper:RemoveSession(p)
	SessionService:RemoveSession(p)
end

function SessionServiceWrapper:RemoveSessionsWithMetadataKey(p)
	SessionService:RemoveSessionsWithMetadataKey(p)
end

function SessionServiceWrapper:GetMetadata(p, p2)
	return SessionService:GetMetadata(p, p2)
end

function SessionServiceWrapper:SetMetadata(p, p2, value)
	SessionService:SetMetadata(p, p2, value)
end

function SessionServiceWrapper:RemoveMetadata(p, p2)
	SessionService:RemoveMetadata(p, p2)
end

function SessionServiceWrapper:SessionExists(path)
	return SessionService:SessionExists(path)
end

function SessionServiceWrapper:GetSessionTag(p)
	return SessionService:GetSessionTag(p)
end

function SessionServiceWrapper:generateSessionInfoString(p, p2, direction, p3)
	return SessionService:GenerateSessionInfoString(p, p2, direction, p3)
end

return SessionServiceWrapper
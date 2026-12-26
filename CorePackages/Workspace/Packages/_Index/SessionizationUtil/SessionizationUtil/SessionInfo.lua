local SessionizationUtil = script:FindFirstAncestor("SessionizationUtil")
local parent = SessionizationUtil.Parent

local SessionService = game:GetService("SessionService")
local SessionType = require(parent.RobloxAppSessionization).SessionType

local SessionInfo = {}
SessionInfo.__index = SessionInfo

function SessionInfo.new(level, sessionId: string?, tagName: string?, creationTimestamp: number?, metadata)
	local self = setmetatable({}, SessionInfo)

	self.level = level
	self.sessionId = sessionId
	self.tagName = tagName
	self.creationTimestamp = creationTimestamp
	self.metadata = metadata or {}

	return self
end

function SessionInfo:__tostring(): string
	local count = 0
	for _ in pairs(self.metadata) do
		count += 1
	end

	return string.format(
		"SessionInfo{level=%s, sessionId=%s, tagName=%s, creationTimestamp=%s, metadata_count=%d}",
		tostring(self.level),
		tostring(self.sessionId),
		tostring(self.tagName),
		tostring(self.creationTimestamp),
		count
	)
end

function SessionInfo.getSessionByLevel(level)
	local v, sessionTag
	local entry = SessionType.StructuralIdentifier[level]

	if level == SessionType.StructuralIdentifier.Level0 then
		v = SessionService:GetRootSID()
		sessionTag = nil
	elseif entry then
		if SessionService:SessionExists(entry) then
			v = SessionService:GetSessionID(entry)
			sessionTag = SessionService:GetSessionTag(entry)
		else
			v = nil
			sessionTag = nil
		end
	else
		v = nil
		sessionTag = nil
	end

	return SessionInfo.new(
		level,
		v,
		sessionTag,
		nil,
		{}
	)
end

return SessionInfo
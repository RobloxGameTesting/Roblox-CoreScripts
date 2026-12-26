local SquadsCore = script:FindFirstAncestor("SquadsCore")
local parent = SquadsCore.Parent

local SocialService = game:GetService("SocialService")

local SharedFlags = require(parent.SharedFlags)

local validateSquadId = require(SquadsCore.Common.validateSquadId)

local class = {}
class.__index = class

local FFlagPartyDevAPIToRespectThirdPartySettingsEnabled = SharedFlags.FFlagPartyDevAPIToRespectThirdPartySettingsEnabled

function class.new()
	return setmetatable({
		isLeaveSquadPending = false,
		lastFiredSquadId = "",
	}, class)
end

function class:setLeaveSquadPendingAndFireEvent(isLeaveSquadPending: boolean, flag: boolean)
	if self:_setLeaveSquadPending(isLeaveSquadPending) then
		self:fireSquadChangeEvent(nil, flag)
	end
end

function class:fireSquadChangeEvent(value: string?, flag: boolean)
	local lastFiredSquadId = value or ""
	assert(lastFiredSquadId == "" or validateSquadId(lastFiredSquadId), "Try to fire with wrong squadId")

	if lastFiredSquadId ~= "" then
		self:_setLeaveSquadPending(false)
	end

	if (not self.isLeaveSquadPending or lastFiredSquadId ~= "") and self.lastFiredSquadId ~= lastFiredSquadId then
		self.lastFiredSquadId = lastFiredSquadId
		SocialService:UpdatePlayerPartyData(
			lastFiredSquadId,
			if FFlagPartyDevAPIToRespectThirdPartySettingsEnabled then not flag else nil
		)
	end
end

function class:_setLeaveSquadPending(isLeaveSquadPending: boolean): boolean
	if self.isLeaveSquadPending ~= isLeaveSquadPending then
		self.isLeaveSquadPending = isLeaveSquadPending
		return true
	end

	return false
end

class.default = class.new()
return class.default
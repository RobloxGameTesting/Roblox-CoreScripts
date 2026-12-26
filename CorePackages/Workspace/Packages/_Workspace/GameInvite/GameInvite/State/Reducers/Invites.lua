local parent = script.Parent
local parent2 = parent.Parent
local actions = parent2.Actions
local parent3 = parent2.Parent
local parent4 = parent3.Parent

local Immutable = require(parent4.AppCommonLib).Immutable

local ReceivedUserInviteStatus = require(actions.ReceivedUserInviteStatus)
local ResetUserInviteStatus = require(actions.ResetUserInviteStatus)
return function(options, data)
	options = options or {}

	if data.type == ReceivedUserInviteStatus.name then
		options = Immutable.Set(options, data.userId, data.inviteStatus)
	elseif data.type == ResetUserInviteStatus.name then
		options = {}
	end

	return options
end
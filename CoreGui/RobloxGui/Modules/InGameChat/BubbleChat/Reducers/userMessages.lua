local CorePackages = game:GetService("CorePackages")

local CoreGui = game:GetService("CoreGui")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local Cryo = require(CorePackages.Packages.Cryo)
local Rodux = require(CorePackages.Packages.Rodux)
local AddMessage = require(script.Parent.Parent.Actions.AddMessage)
local RemoveMessage = require(script.Parent.Parent.Actions.RemoveMessage)
local PlayerRemoved = require(RobloxGui.Modules.VoiceChat.Actions.PlayerRemoved)

local reducer = Rodux.createReducer(
	{},
	{
		[AddMessage.name] = function(byUserId, err)
			local v = byUserId[err.message.userId] or {}

			return Cryo.Dictionary.join(byUserId, {
				[err.message.userId] = Cryo.List.join(v, { err.message.id }),
			})
		end,

		[RemoveMessage.name] = function(byUserId, err)
			local entry = byUserId[err.message.userId]

			if entry then
				if #entry == 1 and entry[1] == err.message.id then
					return Cryo.Dictionary.join(byUserId, { [err.message.userId] = Cryo.None })
				end
				return Cryo.Dictionary.join(byUserId, {
					[err.message.userId] = Cryo.List.filter(entry, function(id)
						return id ~= err.message.id
					end),
				})
			end

			return byUserId
		end,

		[PlayerRemoved.name] = function(byUserId, p)
			local entry = byUserId[p.userId]

			if entry then
				return Cryo.Dictionary.join(byUserId, { [p.userId] = Cryo.None })
			end
			return byUserId
		end,
	}
)

return reducer
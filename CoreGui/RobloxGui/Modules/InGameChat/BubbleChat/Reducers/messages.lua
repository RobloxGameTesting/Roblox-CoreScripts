local CorePackages = game:GetService("CorePackages")

local Cryo = require(CorePackages.Packages.Cryo)
local Rodux = require(CorePackages.Packages.Rodux)
local AddMessage = require(script.Parent.Parent.Actions.AddMessage)
local RemoveMessage = require(script.Parent.Parent.Actions.RemoveMessage)
local SetMessageText = require(script.Parent.Parent.Actions.SetMessageText)

local reducer = Rodux.createReducer(
	{},
	{
		[AddMessage.name] = function(p, err)
			return Cryo.Dictionary.join(p, { [err.message.id] = err.message })
		end,

		[RemoveMessage.name] = function(p, err)
			return Cryo.Dictionary.join(p, { [err.message.id] = Cryo.None })
		end,

		[SetMessageText.name] = function(byMessageId, p)
			local entry = byMessageId[p.messageId]
			if not entry then
				return byMessageId
			end

			return Cryo.Dictionary.join(byMessageId, {
				[p.messageId] = Cryo.Dictionary.join(entry, { text = p.newText }),
			})
		end,
	}
)

return reducer
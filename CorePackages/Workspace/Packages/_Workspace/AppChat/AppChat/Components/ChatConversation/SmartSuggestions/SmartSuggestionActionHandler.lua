local Types = require(script.Parent.Types)

local SuggestionType = Types.SuggestionType

local function createSmartSuggestionActionHandler(data)
	local functions = {
		[SuggestionType.Message] = function(err, p: string)
			return data.sendMessage(p, err.message.text)
		end,
		[SuggestionType.GameCard] = function(p, p2: string)
			return data.sendGameLinkChatMessage(p2, p.game_card.universe_id)
		end,
		[SuggestionType.StartParty] = function(_, p: string)
			return data.startParty(p)
		end,
	}

	return function(p, p2: string)
		local fn = functions[p.type]
		if not fn then
			error(`SmartSuggestionActionHandler: unknown suggestion type "{tostring(p.type)}"`)
		end
		return fn(p, p2)
	end
end

return { createSmartSuggestionActionHandler = createSmartSuggestionActionHandler }
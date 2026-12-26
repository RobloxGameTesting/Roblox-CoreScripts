local perUserAppStorage = require(script.Parent.perUserAppStorage)

local U13PolicyToastStorage = {}

function U13PolicyToastStorage.hasBeenShown(): boolean
	local entry = perUserAppStorage.getEntry("ExpChatDictationU13PolicyToast")
	return entry.shown == true
end

function U13PolicyToastStorage.markShown()
	perUserAppStorage.updateEntry("ExpChatDictationU13PolicyToast", function(p)
		if p.shown == true then
			return nil
		end
		p.shown = true
		return p
	end)
end

return U13PolicyToastStorage
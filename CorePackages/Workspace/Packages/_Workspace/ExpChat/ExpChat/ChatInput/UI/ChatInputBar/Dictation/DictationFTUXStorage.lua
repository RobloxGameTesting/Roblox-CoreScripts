local parent = script:FindFirstAncestor("ExpChat").Parent

local perUserAppStorage = require(parent.ExpChatShared.perUserAppStorage)

local DictationFTUXStorage = {}

function DictationFTUXStorage.hasBeenDismissed(): boolean
	local entry = perUserAppStorage.getEntry("ExpChatDictationFtux")
	return entry.dismissed == true
end

function DictationFTUXStorage.markDismissed()
	perUserAppStorage.updateEntry("ExpChatDictationFtux", function(p)
		if p.dismissed == true then
			return nil
		end
		p.dismissed = true
		return p
	end)
end

function DictationFTUXStorage.hasBeenUsed(): boolean
	local entry = perUserAppStorage.getEntry("ExpChatDictationFtux")
	return entry.used == true
end

function DictationFTUXStorage.markUsed()
	perUserAppStorage.updateEntry("ExpChatDictationFtux", function(p)
		if p.used == true then
			return nil
		end
		p.used = true
		return p
	end)
end

return DictationFTUXStorage
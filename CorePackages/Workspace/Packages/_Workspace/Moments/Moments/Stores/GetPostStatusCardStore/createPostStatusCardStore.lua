local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local MomentsTypes = require(parent.MomentsTypes)
local SharedFlags = require(parent.SharedFlags)
local Signals = require(parent.Signals)

local function createPostStatusCardStore()
	local signal, fn = Signals.createSignal({})
	local set = {}
	local set2 = {}
	local set3 = {}
	local set4 = {}
	local v = if SharedFlags.FFlagMomentsPostFeedbackListener then {} else nil
	local idSet = {}
	local idSet2 = {}
	local set5 = {}
	local v2

	local function forgetCardFields(key: string) -- 2 equivalent calls inferred from this helper
		if v2 ~= nil then
			v2[key] = nil
		end
	end

	local function add(p)
		if idSet[p.id] then
			return
		end
		idSet[p.id] = true
		if SharedFlags.FFlagMomentsPostFeedbackListener then
			forgetCardFields(p.id) -- inferred equivalent call
		end
		if p.cardType == "Live" then
			idSet2[p.id] = true
		end
		set[p.id] = nil
		set2[p.id] = nil
		if SharedFlags.FFlagMomentsPostFeedbackListener and v ~= nil and v[p.id] then
			return
		end
		local clone = table.clone(signal(false))
		table.insert(clone, 1, p)
		fn(clone)
	end

	local function markUploading(key: string)
		if not idSet[key] then
			set2[key] = true
		end
	end

	local function isUploading(key: string): boolean
		return set2[key] == true
	end

	local function awaitLiveCard(key: string)
		set2[key] = nil
		if not idSet[key] then
			set[key] = true
		end
	end

	local function isAwaitingLiveCard(key: string): boolean
		return set[key] == true
	end

	local function setCardFields(cardFields)
		local v = v2 or {}
		v[cardFields.id] = cardFields
		v2 = v
	end

	local function getCardFields(key: string)
		return if v2 ~= nil then v2[key] else nil
	end

	local function markToastHiddenFor(key: string)
		set3[key] = true
	end

	local function hadToastHidden(key: string): boolean
		return set3[key] == true
	end

	local function markToastProbablySpentFor(key: string)
		set4[key] = true
	end

	local function hadToastProbablySpent(key: string): boolean
		return set4[key] == true
	end

	local function stopAwaitingLiveCard(key: string, p)
		set2[key] = nil
		if SharedFlags.FFlagMomentsPostFeedbackListener then
			forgetCardFields(key) -- inferred equivalent call
		end
		if not set[key] then
			return
		end
		set[key] = nil
		if p ~= nil and set3[key] then
			add(p)
		end
	end

	local function dismiss(id: string)
		local list = {}
		for _, v in signal(false) do
			if v.id ~= id then
				table.insert(list, v)
			end
		end
		fn(list)
	end

	local function markToastSeenFor(id: string): string
		if v == nil then
			return "none"
		end
		v[id] = true
		if set5[id] then
			return "kept"
		end
		for _, v3 in signal(false) do
			if v3.id == id then
				dismiss(id)
				return "removed"
			end
		end
		return "none"
	end

	local function hasHadLiveCard(key: string): boolean
		return idSet2[key] == true
	end

	local function hasHadCard(key: string): boolean
		return idSet[key] == true
	end

	local function markShown(key: string): boolean
		if set5[key] then
			return false
		end
		set5[key] = true
		return true
	end

	local function reset()
		set = {}
		set2 = {}
		set3 = {}
		set4 = {}
		v = if SharedFlags.FFlagMomentsPostFeedbackListener then {} else nil
		idSet = {}
		idSet2 = {}
		set5 = {}
		v2 = nil
		fn({})
	end

	return {
		getCards = signal,
		add = add,
		markUploading = markUploading,
		isUploading = isUploading,
		awaitLiveCard = awaitLiveCard,
		isAwaitingLiveCard = isAwaitingLiveCard,
		setCardFields = setCardFields,
		getCardFields = getCardFields,
		markToastHiddenFor = markToastHiddenFor,
		hadToastHidden = hadToastHidden,
		markToastProbablySpentFor = markToastProbablySpentFor,
		hadToastProbablySpent = hadToastProbablySpent,
		markToastSeenFor = markToastSeenFor,
		stopAwaitingLiveCard = stopAwaitingLiveCard,
		dismiss = dismiss,
		hasHadLiveCard = hasHadLiveCard,
		hasHadCard = hasHadCard,
		markShown = markShown,
		reset = reset,
	}
end

return createPostStatusCardStore
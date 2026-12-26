local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsExperimental = require(parent.SignalsExperimental)

local useStableSignal = require(ChatUIPrimitives.Hooks.useStableSignal)

local function useMessagePool(data)
	local ref = React.useRef({})
	local ref2 = React.useRef({})
	local ref3 = React.useRef(0)

	local maxSlots = data.maxSlots or 50

	local ref4 = React.useRef(data.createSlotElement)
	ref4.current = data.createSlotElement

	local stableSignal, fn = useStableSignal({})

	local function publishChildrenFromCache()
		local elementsByStableKey = {}
		for _, v in ref.current do
			elementsByStableKey[v.stableKey] = v.element
		end
		for _, v in ref2.current do
			elementsByStableKey[v.stableKey] = v.element
		end
		fn(elementsByStableKey)
	end

	local function rebuildElementsFromFactory()
		local current = ref4.current
		for _, v in ref.current do
			v.element = current({
				getMessageId = v.getMessageId,
				getLayoutOrder = v.getLayoutOrder,
			})
		end
		for _, v in ref2.current do
			v.element = current({
				getMessageId = v.getMessageId,
				getLayoutOrder = v.getLayoutOrder,
			})
		end
		publishChildrenFromCache()
	end

	local function reconcile(messageIds) -- 2 equivalent calls inferred from this helper
		SignalsExperimental.batch(function()
			local current = ref.current
			local refCurrent = ref2.current
			local flag = false

			local len = #messageIds
			local start = math.max(1, len - maxSlots + 1)

			local messageIdSet = {}
			for i = start, len do
				messageIdSet[messageIds[i]] = true
			end

			for k, v in current do
				if not messageIdSet[k] then
					v.setMessageId(nil)
					refCurrent[#refCurrent + 1] = v
					current[k] = nil
				end
			end

			for i = start, len do
				local messageId = messageIds[i]
				if not current[messageId] then
					local v

					if #refCurrent > 0 then
						v = refCurrent[#refCurrent]
						refCurrent[#refCurrent] = nil
						v.setMessageId(messageId)
					else
						ref3.current += 1
						local stableKey = "slot-" .. ref3.current
						local signal, setMessageId = Signals.createSignal(messageId)
						local signal2, setLayoutOrder = Signals.createSignal(0)
						v = {
							stableKey = stableKey,
							getMessageId = signal,
							setMessageId = setMessageId,
							getLayoutOrder = signal2,
							setLayoutOrder = setLayoutOrder,
							element = ref4.current({
								getMessageId = signal,
								getLayoutOrder = signal2,
							}),
						}
						flag = true
					end
					current[messageId] = v
				end
			end

			local minLayoutOrder = 0
			for i = start, len do
				local entry = current[messageIds[i]]
				if entry == nil then
					continue
				end
				local layoutOrder = entry.getLayoutOrder(false)
				if layoutOrder <= minLayoutOrder then
					layoutOrder = minLayoutOrder + 1
					entry.setLayoutOrder(layoutOrder)
				end
				minLayoutOrder = layoutOrder
			end

			if flag then
				publishChildrenFromCache()
			end
		end)
	end

	local ref5 = React.useRef(false)
	if not ref5.current then
		ref5.current = true
		reconcile(data.messageIdsSignal()) -- inferred equivalent call
	end

	React.useEffect(function()
		local effect = Signals.createEffect(function(p)
			reconcile(data.messageIdsSignal(p)) -- inferred equivalent call
		end)
		return effect
	end, { data.messageIdsSignal, fn, maxSlots })

	local ref6 = React.useRef(false)

	React.useEffect(function()
		if not ref6.current then
			ref6.current = true
			return
		end
		rebuildElementsFromFactory()
	end, { data.createSlotElement })

	return stableSignal
end

return useMessagePool
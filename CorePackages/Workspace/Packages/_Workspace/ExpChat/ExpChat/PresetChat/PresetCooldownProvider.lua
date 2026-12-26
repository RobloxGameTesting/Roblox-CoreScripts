local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local GetPresetChatStore = require(ExpChat.Stores.GetPresetChatStore)
local PresetCooldownContext = require(script.Parent.PresetCooldownContext)

local function PresetCooldownProvider(props)
	local presetChatStore = GetPresetChatStore(false)
	local endsAt = SignalsReact.useSignalState(presetChatStore.getPresetCooldownEndsAt)
	local isCooldownActive = endsAt ~= nil and os.clock() < endsAt

	React.useEffect(function()
		if endsAt == nil then
			return
		end
		local timeLeft = endsAt - os.clock()
		if timeLeft <= 0 then
			presetChatStore.setPresetCooldownEndsAt(nil)
			return
		end
		local flag = false
		task.delay(timeLeft, function()
			if flag then
				return
			end
			if presetChatStore.getPresetCooldownEndsAt(false) == endsAt then
				presetChatStore.setPresetCooldownEndsAt(nil)
			end
		end)
		return function()
			flag = true
		end
	end, { endsAt, presetChatStore.setPresetCooldownEndsAt, presetChatStore.getPresetCooldownEndsAt })

	local value = React.useMemo(function()
		return {
			endsAt = endsAt,
			isCooldownActive = isCooldownActive,
		}
	end, { endsAt, isCooldownActive })

	return React.createElement(PresetCooldownContext.Provider, { value = value }, props.children)
end

return PresetCooldownProvider
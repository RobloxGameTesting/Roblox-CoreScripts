local Package = script.Parent.Parent

local React = require(Package.React)
local useEventConnection = require(Package.ReactUtils).useEventConnection

local FFlagExpChatTextChannelWindowFontOverride = require(script.Parent.Flags.FFlagExpChatTextChannelWindowFontOverride)
local EngineFeatureTextChannelWindowShowAvatars = require(script.Parent.Flags.EngineFeatureTextChannelWindowShowAvatars)

local fFlagExpChatMessageListInlineMetrics = require(Package.ChatUIPrimitives).Flags.FFlagExpChatMessageListInlineMetrics

local function resolveTarget(instance) -- 2 equivalent calls inferred from this helper
	local target = instance.Target
	if target and target:IsA("TextChannel") then
		return target
	end
	return nil
end

local function resolveFontOverride(instance) -- 3 equivalent calls inferred from this helper
	if not FFlagExpChatTextChannelWindowFontOverride then
		return nil
	end
	if instance.UseDefaultFont then
		return nil
	end
	return instance.FontFace
end

local function resolveShowAvatars(instance): boolean -- 2 equivalent calls inferred from this helper
	if not EngineFeatureTextChannelWindowShowAvatars then
		return false
	end
	return instance.ShowAvatars == true
end

local function useTextChannelWindowProps(instance)
	local target, setTarget = React.useState(function()
		return resolveTarget(instance) -- inferred equivalent call
	end)

	local backgroundColor, setBackgroundColor = React.useState(function()
		return instance.BackgroundColor3
	end)

	local ref = React.useRef(target)

	useEventConnection(instance:GetPropertyChangedSignal("Target"), function()
		local target = resolveTarget(instance) -- inferred equivalent call
		ref.current = target

		setTarget(target)
	end, { instance })

	useEventConnection(instance:GetPropertyChangedSignal("BackgroundColor3"), function()
		setBackgroundColor(instance.BackgroundColor3)
	end, { instance })

	local state
	if FFlagExpChatTextChannelWindowFontOverride then
		local setState
		state, setState = React.useState(function()
			return resolveFontOverride(instance) -- inferred equivalent call
		end)

		useEventConnection(instance:GetPropertyChangedSignal("FontFace"), function()
			setState(resolveFontOverride(instance)) -- inferred equivalent call
		end, { instance })

		useEventConnection(instance:GetPropertyChangedSignal("UseDefaultFont"), function()
			setState(resolveFontOverride(instance)) -- inferred equivalent call
		end, { instance })
	end

	local state2 = false
	if fFlagExpChatMessageListInlineMetrics and EngineFeatureTextChannelWindowShowAvatars then
		local setState
		state2, setState = React.useState(function()
			return resolveShowAvatars(instance) -- inferred equivalent call
		end)

		useEventConnection(instance:GetPropertyChangedSignal("ShowAvatars"), function()
			setState(resolveShowAvatars(instance)) -- inferred equivalent call
		end, { instance })
	end

	return {
		target = target,
		backgroundColor = backgroundColor,
		fontOverride = state,
		showAvatars = state2,
	}
end

return useTextChannelWindowProps
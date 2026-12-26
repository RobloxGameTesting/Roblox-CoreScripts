local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent

local React = require(parent.React)

local FFlagExpChatComposerInputBarFigmaParity = require(ExpChat.Flags.FFlagExpChatComposerInputBarFigmaParity)

local Localization = require(ExpChat.Localization)

local useDictationInputBar = require(script.Parent.useDictationInputBar)

local function lerp(a: number, b: number, t: number): number -- 4 equivalent calls inferred from this helper
	return a + (b - a) * t
end

local function useDictationTextArea(data, p)
	local localization = Localization.useLocalization({
		transcribingText = "CoreScripts.TextChat.ChatWindow.Transcribing",
	})
	local transcribingText = if localization.transcribingText and localization.transcribingText ~= ""
		then localization.transcribingText
		else "Transcribing..."

	local isAudioActive = if data then data.dictation.bindings.isAudioActive else nil
	local chatInputBarSettings = if data then data.chatInputBarSettings else nil
	local state = if data then data.state else nil
	local isTranscribing = if data then data.isTranscribing else false

	local v = if p.showPlaceholderText and not FFlagExpChatComposerInputBarFigmaParity then 0.5 else 0

	local textTransparency = React.useMemo(function()
		if isAudioActive == nil then
			return p.transparencyValue:map(function(t: number)
				return lerp(v, 1, t) -- inferred equivalent call
			end)
		end
		return React.joinBindings({
			fade = p.transparencyValue,
			hide = isAudioActive,
		}):map(function(value)
			return lerp(if value.hide then 1 else v, 1, value.fade) -- inferred equivalent call
		end)
	end, { p.transparencyValue, isAudioActive, v })

	local textStrokeTransparency = if chatInputBarSettings then chatInputBarSettings.TextStrokeTransparency else 0
	local textStrokeTransparency2 = React.useMemo(function()
		if isAudioActive == nil then
			return p.transparencyValue:map(function(t: number)
				return lerp(textStrokeTransparency, 1, t) -- inferred equivalent call
			end)
		end
		return React.joinBindings({
			fade = p.transparencyValue,
			hide = isAudioActive,
		}):map(function(value)
			return lerp(if value.hide then 1 else textStrokeTransparency, 1, value.fade) -- inferred equivalent call
		end)
	end, { p.transparencyValue, isAudioActive, textStrokeTransparency })

	local customTextBoxRef = if data then data.customTextBoxRef else nil
	local textBoxRef = if data then data.textBoxRef else nil
	local placeholderColor3 = if chatInputBarSettings then chatInputBarSettings.PlaceholderColor3 else nil
	local textColor3 = if chatInputBarSettings then chatInputBarSettings.TextColor3 else nil
	React.useEffect(
		function()
			if customTextBoxRef == nil or textBoxRef == nil then
				return
			end
			local current = if customTextBoxRef.current then customTextBoxRef.current else textBoxRef.current
			if current == nil then
				return
			end
			if isTranscribing then
				current.Text = transcribingText
				current.TextEditable = false
				current.TextColor3 = placeholderColor3
			else
				current.TextEditable = true
				current.TextColor3 = textColor3

				if current.Text == transcribingText then
					current.Text = ""
				end
			end
		end,
		{
			state,
			isTranscribing,
			transcribingText,
			customTextBoxRef,
			textBoxRef,
			placeholderColor3,
			textColor3,
		}
	)

	return {
		textTransparency = textTransparency,
		textStrokeTransparency = textStrokeTransparency2,
	}
end

return useDictationTextArea
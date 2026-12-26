local ContextActionService = game:GetService("ContextActionService")
local UserInputService = game:GetService("UserInputService")

local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent
local Cryo = require(parent.Cryo)
local React = require(parent.React)

local internalProviders = require(script.Parent.internalProviders)

local SharedFlags = require(parent.SharedFlags)
local FFlagExpChatAutocompleteOptimization = SharedFlags.FFlagExpChatAutocompleteOptimization

local FFlagExpChatAutocompleteLazyBuild = require(ChatUIPrimitives.Flags.FFlagExpChatAutocompleteLazyBuild)
local FFlagExpChatMemoizeAutocompleteCallback = require(ChatUIPrimitives.Flags.FFlagExpChatMemoizeAutocompleteCallback)
local FFlagExpChatAutocompleteResyncKeyboardOnPick = require(ChatUIPrimitives.Flags.FFlagExpChatAutocompleteResyncKeyboardOnPick)

local FFlagExpChatLegacyAutocompleteReportFocusAfterPick = require(ChatUIPrimitives.Flags.FFlagExpChatLegacyAutocompleteReportFocusAfterPick)

local options = {
	activated = false,
	results = {},
	selectedIndex = 0,
	keyboardIndex = 0,
	currentMatch = nil,
}

local function spliceInto(current, replaceStart: number, replaceFinish: number, replacement: string): number -- 3 equivalent calls inferred from this helper
	local text = current.Text
	current.Text = string.sub(text, 1, replaceStart - 1) .. replacement .. string.sub(text, replaceFinish + 1)
	local cursorPosition = replaceStart + #replacement
	current.CursorPosition = cursorPosition
	return cursorPosition
end

local function releaseForWrite(current): boolean -- 2 equivalent calls inferred from this helper
	if current ~= nil and current:IsFocused() then
		current:ReleaseFocus()
		return true
	end
	return false
end

local function useChatAutocompleteEngine(p, p2, current)
	local commands = if p2 then p2.commands else nil
	local current2 = if p2 and p2.emojis then true else false

	local current3 = React.useMemo(function()
		if not commands and not current2 then
			return nil
		end
		if FFlagExpChatAutocompleteOptimization then
			local emojiStructure
			if current2 and not FFlagExpChatAutocompleteLazyBuild then
				emojiStructure = internalProviders.getEmojiStructure()
			end

			return {
				emoji = emojiStructure,
				command = if commands then internalProviders.buildCommandTrie(commands) else nil,
			}
		end
		return internalProviders.buildTrie(commands, current2)
	end, { commands or false, current2 })

	local current4, setCurrent = React.useState(options)
	local ref = React.useRef(0)
	local ref2 = React.useRef(false)
	local ref3 = React.useRef(current4)
	ref3.current = current4
	local ref4 = React.useRef(current3)
	ref4.current = current3
	local ref5 = React.useRef(current2)
	ref5.current = current2

	local ref6 = if FFlagExpChatLegacyAutocompleteReportFocusAfterPick or FFlagExpChatAutocompleteResyncKeyboardOnPick
		then React.useRef(current)
		else nil

	if ref6 ~= nil then
		ref6.current = current
	end

	local function reportRefocus(object) -- 5 equivalent calls inferred from this helper
		local current = if ref6 ~= nil then ref6.current else nil
		if current ~= nil and object:IsFocused() then
			current()
		end
	end

	local function recaptureAfterWrite(current, flag: boolean, cursorPosition: number?) -- 2 equivalent calls inferred from this helper
		current:CaptureFocus()
		if flag and cursorPosition ~= nil then
			current.CursorPosition = cursorPosition
		end
		if flag or FFlagExpChatLegacyAutocompleteReportFocusAfterPick then
			reportRefocus(current) -- inferred equivalent call
		end
	end

	local text = "ChatAutocompleteSink_" .. tostring(p)

	React.useEffect(function()
		local current = p.current
		if not current or not p2 then
			return
		end
		local cursorPositionChangedConnection = current:GetPropertyChangedSignal("CursorPosition"):Connect(function()
			local cursorPosition = current.CursorPosition
			if cursorPosition >= 0 then
				ref.current = cursorPosition
			end
		end)
		return function()
			cursorPositionChangedConnection:Disconnect()
		end
	end, { p.current, p2 })

	local function spliceResultImpl(key: number)
		local current = ref3.current
		local result = current.results[key]
		local current5 = p.current
		local currentMatch = current.currentMatch
		if not result or not current5 or not currentMatch then
			return nil
		end

		local cursorPosition = spliceInto( -- inferred equivalent call
			current5,
			currentMatch.replaceStart,
			currentMatch.replaceFinish,
			internalProviders.formatReplacement(result)
		)
		setCurrent(options)
		return cursorPosition
	end

	local fn =
		if FFlagExpChatMemoizeAutocompleteCallback then React.useCallback(spliceResultImpl, { p }) else spliceResultImpl

	local function commitSelectionImpl(p3: number)
		ref2.current = true
		if FFlagExpChatAutocompleteResyncKeyboardOnPick then
			local result = releaseForWrite(p.current) -- inferred equivalent call
			local cursorPosition = fn(p3)
			task.defer(function()
				ref2.current = false
				local current = p.current
				if current then
					recaptureAfterWrite(current, result, cursorPosition) -- inferred equivalent call
				end
			end)
			return
		end
		fn(p3)
		task.defer(function()
			ref2.current = false
			local current = p.current
			if current then
				current:CaptureFocus()
				if FFlagExpChatLegacyAutocompleteReportFocusAfterPick then
					reportRefocus(current) -- inferred equivalent call
				end
			end
		end)
	end

	local commitSelection
	if FFlagExpChatMemoizeAutocompleteCallback then
		commitSelection = React.useCallback(commitSelectionImpl, { fn, p })
	else
		commitSelection = commitSelectionImpl
	end

	React.useEffect(function()
		if not p2 then
			return
		end
		local inputBeganConnection = UserInputService.InputBegan:Connect(function(input)
			local current = ref3.current
			if not current.activated or #current.results == 0 then
				return
			end

			if input.KeyCode == Enum.KeyCode.Up then
				setCurrent(function(data)
					local v
					if data.selectedIndex <= 0 then
						v = 1
					elseif data.selectedIndex == 1 then
						v = #data.results
					else
						v = data.selectedIndex - 1
					end

					return {
						activated = data.activated,
						results = data.results,
						selectedIndex = v,
						keyboardIndex = v,
						currentMatch = data.currentMatch,
					}
				end)
			elseif input.KeyCode == Enum.KeyCode.Down then
				setCurrent(function(data)
					local v = data.selectedIndex + 1
					if v > #data.results then
						v = 1
					end
					return {
						activated = data.activated,
						results = data.results,
						selectedIndex = v,
						keyboardIndex = v,
						currentMatch = data.currentMatch,
					}
				end)
			elseif input.KeyCode == Enum.KeyCode.Escape then
				setCurrent(options)
				local current5 = p.current
				task.defer(function()
					if current5 then
						current5:CaptureFocus()
						current5.CursorPosition = ref.current
						if FFlagExpChatLegacyAutocompleteReportFocusAfterPick then
							reportRefocus(current5) -- inferred equivalent call
						end
					end
				end)
			end
		end)
		return function()
			inputBeganConnection:Disconnect()
		end
	end, { p2 })

	React.useEffect(function()
		if not current4.activated or #current4.results == 0 then
			return
		end
		ContextActionService:BindCoreAction(text, function()
			return Enum.ContextActionResult.Sink
		end, false, Enum.KeyCode.Up, Enum.KeyCode.Down, Enum.KeyCode.Escape)
		return function()
			ContextActionService:UnbindCoreAction(text)
		end
	end, { current4.activated, #current4.results })

	local onTextChanged = React.useCallback(function(p3: string)
		if ref2.current then
			return
		end
		local current = ref4.current
		if not current then
			return
		end
		local current5 = p.current
		local v = if current5 and current5.CursorPosition >= 0 then current5.CursorPosition else ref.current

		if ref5.current and current5 then
			local matchColonCompletion = internalProviders.matchColonCompletion(p3, v)
			if matchColonCompletion and FFlagExpChatAutocompleteResyncKeyboardOnPick then
				ref2.current = true
				local result = releaseForWrite(current5) -- inferred equivalent call
				local cursorPosition = spliceInto( -- inferred equivalent call
					current5,
					matchColonCompletion.replaceStart,
					matchColonCompletion.replaceFinish,
					matchColonCompletion.replacement
				)
				task.defer(function()
					ref2.current = false
					local current = p.current
					if current then
						recaptureAfterWrite(current, result, cursorPosition) -- inferred equivalent call
					end
				end)
				if ref3.current.activated then
					setCurrent(options)
				end
				return
			end
			if matchColonCompletion then
				ref2.current = true
				spliceInto( -- inferred equivalent call
					current5,
					matchColonCompletion.replaceStart,
					matchColonCompletion.replaceFinish,
					matchColonCompletion.replacement
				)
				task.defer(function()
					ref2.current = false
					local current = p.current
					if current then
						current:CaptureFocus()
						if FFlagExpChatLegacyAutocompleteReportFocusAfterPick then
							reportRefocus(current) -- inferred equivalent call
						end
					end
				end)
				if ref3.current.activated then
					setCurrent(options)
				end
				return
			end
		end

		local currentMatch = internalProviders.matchTrigger(p3, v)
		if currentMatch then
			if
				FFlagExpChatAutocompleteOptimization
				and FFlagExpChatAutocompleteLazyBuild
				and ref5.current
				and not current.emoji
				and string.sub(currentMatch.query, 1, 1) == ":"
			then
				current.emoji = internalProviders.getEmojiStructure()
			end

			local results
			if FFlagExpChatAutocompleteOptimization then
				results = internalProviders.searchStructures(current, currentMatch.query)
			else
				results = internalProviders.search(current, currentMatch.query)
			end
			if #results > 20 then
				results = Cryo.List.getRange(results, 1, 20)
			end
			setCurrent({
				activated = #results > 0,
				results = results,
				selectedIndex = 0,
				keyboardIndex = 0,
				currentMatch = currentMatch,
			})
			return
		end

		if ref3.current.activated then
			setCurrent(options)
		end
	end, {})

	local interceptSend = React.useCallback(function(textBox, flag: boolean): boolean
		if not flag then
			return false
		end
		local current = ref3.current
		if not current.activated or #current.results == 0 then
			return false
		end
		if current.selectedIndex < 1 then
			return false
		end
		ref2.current = true
		fn(current.selectedIndex)
		task.defer(function()
			ref2.current = false
			if textBox then
				textBox:CaptureFocus()
				if FFlagExpChatLegacyAutocompleteReportFocusAfterPick then
					reportRefocus(textBox) -- inferred equivalent call
				end
			end
		end)
		return true
	end, { if FFlagExpChatMemoizeAutocompleteCallback then fn else nil })

	local dismiss = React.useCallback(function()
		setCurrent(options)
	end, {})

	local setSelectedIndex = React.useCallback(function(selectedIndex: number)
		setCurrent(function(data)
			return {
				activated = data.activated,
				results = data.results,
				selectedIndex = math.clamp(selectedIndex, 1, math.max(1, #data.results)),
				keyboardIndex = data.keyboardIndex,
				currentMatch = data.currentMatch,
			}
		end)
	end, {})

	return {
		isOpen = current4.activated and #current4.results > 0,
		results = current4.results,
		selectedIndex = current4.selectedIndex,
		keyboardIndex = current4.keyboardIndex,
		renderEntry = internalProviders.renderEntry,
		onTextChanged = onTextChanged,
		setSelectedIndex = setSelectedIndex,
		commitSelection = commitSelection,
		interceptSend = interceptSend,
		dismiss = dismiss,
	}
end

return useChatAutocompleteEngine
local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent
local React = require(parent.React)

local AutocompleteTypes = require(script.Parent.AutocompleteTypes)
local assertUniqueSourceIds = require(script.Parent.assertUniqueSourceIds)
local textBoxRange = require(script.Parent.textBoxRange)
local useAutocompleteKeyboardNavigation = require(script.Parent.useAutocompleteKeyboardNavigation)
local FFlagExpChatAutocompleteRematchOnCursorMove = require(ChatUIPrimitives.Flags.FFlagExpChatAutocompleteRematchOnCursorMove)
local FFlagExpChatComposerReportFocusAfterPick = require(ChatUIPrimitives.Flags.FFlagExpChatComposerReportFocusAfterPick)
local FFlagExpChatAutocompleteResyncKeyboardOnPick = require(ChatUIPrimitives.Flags.FFlagExpChatAutocompleteResyncKeyboardOnPick)

local options = {
	activated = false,
	sections = {},
	rows = {},
	selectedIndex = 0,
	keyboardIndex = 0,
}

local function nextIndex(keyCode, selectedIndex: number, len: number): number? -- 2 equivalent calls inferred from this helper
	if keyCode == Enum.KeyCode.Up then
		if selectedIndex <= 0 then
			return 1
		elseif selectedIndex == 1 then
			return len
		end
		return selectedIndex - 1
	elseif keyCode == Enum.KeyCode.Down then
		local v = selectedIndex + 1
		if v > len then
			return 1
		end
		return v
	end
	return nil
end

local function indexSources(current) -- 1 equivalent call inferred from this helper
	local sourcesById = {}
	if current == nil then
		return sourcesById
	end
	assertUniqueSourceIds(current.sources)
	for _, source in current.sources do
		sourcesById[source.id] = source
	end
	return sourcesById
end

local function releaseForWrite(current): boolean -- 2 equivalent calls inferred from this helper
	if current:IsFocused() then
		current:ReleaseFocus()
		return true
	end
	return false
end

local function capResults(list, maxResults: number) -- 1 equivalent call inferred from this helper
	if maxResults >= #list then
		return list
	end
	local result = {}
	for i = 1, maxResults do
		result[i] = list[i]
	end
	return result
end

local function useAutocompleteSources(p, current, p2, current2)
	local current3, setCurrent = React.useState(options)
	local ref = React.useRef(current3)
	ref.current = current3

	local ref2 = React.useRef(nil)
	local ref3 = React.useRef({})
	local ref4 = React.useRef(current)
	local ref5 = React.useRef(0)
	local ref6 = React.useRef("")
	local ref7 = React.useRef(false)
	local ref8 = React.useRef(0)
	local ref9 = React.useRef(0)
	local ref10 = React.useRef(current2)
	ref10.current = current2

	local function reportRefocus(current) -- 3 equivalent calls inferred from this helper
		local refCurrent = ref10.current
		if refCurrent ~= nil and current:IsFocused() then
			refCurrent()
		end
	end

	local function readCursor() -- 5 equivalent calls inferred from this helper
		local current = p.current
		if current ~= nil then
			local cursor = textBoxRange.readCursor(current)
			if cursor ~= nil then
				return cursor
			end
		end
		return ref5.current
	end

	local function restoreFocus(p3: number?, flag: boolean?) -- 8 equivalent calls inferred from this helper
		task.defer(function()
			ref7.current = false
			if FFlagExpChatAutocompleteRematchOnCursorMove then
				ref8.current = 0
			end
			local current = p.current
			if current == nil then
				return
			end
			current:CaptureFocus()

			if p3 ~= nil then
				textBoxRange.placeCursor(current, p3)
			end

			if FFlagExpChatComposerReportFocusAfterPick or FFlagExpChatAutocompleteResyncKeyboardOnPick and flag then
				reportRefocus(current) -- inferred equivalent call
			end
		end)
	end

	local function commitRow(key: number): boolean
		local current = ref.current
		local row = current.rows[key]
		local current4 = p.current
		if row == nil or current4 == nil then
			ref7.current = true
			restoreFocus(nil) -- inferred equivalent call
			return false
		end
		local section = current.sections[row.sectionIndex]
		local entry = ref3.current[row.sourceId]
		if section == nil or entry == nil then
			ref7.current = true
			restoreFocus(nil) -- inferred equivalent call
			return false
		end

		local result = entry.select(row.item)

		if result == nil then
			restoreFocus(readCursor()) -- inferred equivalent call
			return true
		end

		if result.kind == "insert" then
			ref7.current = true

			local v
			if FFlagExpChatAutocompleteResyncKeyboardOnPick then
				v = releaseForWrite(current4) -- inferred equivalent call
			end

			local splice, v2 = textBoxRange.splice(current4, section.replaceStart, section.replaceFinish, result.text)
			if splice then
				setCurrent(options)
			end
			restoreFocus(v2, v) -- inferred equivalent call
			return splice == true
		elseif result.kind == "sendDraft" then
			local refCurrent = ref2.current
			local onAction = if refCurrent ~= nil then refCurrent.onAction else nil
			if onAction == nil or not onAction(result) then
				restoreFocus(readCursor()) -- inferred equivalent call
				return true
			end
			ref7.current = true
			current4.Text = ""
			setCurrent(options)
			restoreFocus(1) -- inferred equivalent call
			return true
		end
		restoreFocus(readCursor()) -- inferred equivalent call

		return true
	end

	local callback = React.useCallback(function(value: string)
		if ref7.current then
			return
		end
		local current = ref2.current
		if current == nil then
			return
		end

		if utf8.len(value) == nil then
			if ref.current.activated then
				setCurrent(options)
			end
			return
		end
		local cursor = readCursor() -- inferred equivalent call
		local current4 = p.current
		if current4 ~= nil then
			for _, source in current.sources do
				if source.matchCompletion ~= nil then
					local matchCompletion = source.matchCompletion(value, cursor)
					if matchCompletion ~= nil then
						ref7.current = true

						local v
						if FFlagExpChatAutocompleteResyncKeyboardOnPick then
							v = releaseForWrite(current4) -- inferred equivalent call
						end

						local splice, v2 = textBoxRange.splice(
							current4,
							matchCompletion.replaceStart,
							matchCompletion.replaceFinish,
							matchCompletion.replacement
						)
						if splice then
							if ref.current.activated then
								setCurrent(options)
							end
							restoreFocus(v2, v) -- inferred equivalent call
							return
						end
						ref7.current = false
						if v then
							current4:CaptureFocus()
							reportRefocus(current4) -- inferred equivalent call
						end
					end
				end
			end
		end

		local sections = {}
		local rows = {}
		for _, source in current.sources do
			local matchTrigger = source.matchTrigger(value, cursor)
			if matchTrigger ~= nil then
				local maxResults = if source.maxResults ~= nil then source.maxResults else 20
				local results = capResults(source.search(matchTrigger.query), maxResults) -- inferred equivalent call
				if #results > 0 then
					table.insert(sections, {
						sourceId = source.id,
						results = results,
						replaceStart = matchTrigger.replaceStart,
						replaceFinish = matchTrigger.replaceFinish,
					})
					local sectionIndex = #sections
					for rowIndex, result in results do
						table.insert(rows, {
							sourceId = source.id,
							item = result,
							sectionIndex = sectionIndex,
							rowIndex = rowIndex,
						})
					end
				end
			end
		end

		if #rows > 0 then
			setCurrent({
				activated = true,
				sections = sections,
				rows = rows,
				selectedIndex = 0,
				keyboardIndex = 0,
			})
			return
		end

		if ref.current.activated then
			setCurrent(options)
		end
	end, {})

	React.useEffect(function()
		local current4 = p.current
		if current4 == nil or current == nil then
			return
		end
		local cursorPositionChangedConnection = current4:GetPropertyChangedSignal("CursorPosition"):Connect(function()
			local current = textBoxRange.readCursor(current4)
			if current ~= nil then
				ref5.current = current

				if FFlagExpChatAutocompleteRematchOnCursorMove and os.clock() <= ref8.current then
					ref8.current = 0

					if current4:IsFocused() and current4.Text == ref6.current and current ~= ref9.current then
						callback(current4.Text)
					end
				end
			end
		end)
		return function()
			cursorPositionChangedConnection:Disconnect()
		end
	end, { p.current, current })

	local callback2 = React.useCallback(function(keyCode)
		local current = ref.current
		if not current.activated or #current.rows == 0 then
			return
		end

		if keyCode == Enum.KeyCode.Escape then
			setCurrent(options)
			if FFlagExpChatAutocompleteRematchOnCursorMove then
				ref8.current = 0
			end
			local current4 = p.current
			local refCurrent = ref5.current
			task.defer(function()
				if current4 then
					current4:CaptureFocus()
					textBoxRange.placeCursor(current4, refCurrent)
					if FFlagExpChatComposerReportFocusAfterPick then
						reportRefocus(current4) -- inferred equivalent call
					end
				end
			end)
			return
		end

		if nextIndex(keyCode, current.selectedIndex, #current.rows) == nil then -- inferred equivalent call
			return
		end
		setCurrent(function(data)
			local index = nextIndex(keyCode, data.selectedIndex, #data.rows) -- inferred equivalent call
			if index == nil then
				return data
			end
			return {
				activated = data.activated,
				sections = data.sections,
				rows = data.rows,
				selectedIndex = index,
				keyboardIndex = index,
			}
		end)
	end, {})

	useAutocompleteKeyboardNavigation(
		current3.activated and #current3.rows > 0,
		if current ~= nil then callback2 else nil,
		p2
	)

	React.useEffect(function()
		local current = ref2.current
		if current == nil then
			return
		end
		local flag = false
		local list = {}
		for _, source in current.sources do
			if source.subscribe ~= nil then
				local result = source.subscribe(function()
					if flag then
						return
					end
					callback(ref6.current)
				end)
				table.insert(list, result)
			end
		end
		local current4 = p.current
		local current5 = if current4 ~= nil then current4.Text else ref6.current
		ref6.current = current5
		callback(current5)
		return function()
			flag = true
			for _, item in list do
				item()
			end
			setCurrent(options)
		end
	end, { current, callback })

	local onTextChanged = React.useCallback(function(current: string)
		ref6.current = current
		if FFlagExpChatAutocompleteRematchOnCursorMove and not ref7.current then
			ref8.current = os.clock() + 0.5
			ref9.current = readCursor() -- inferred equivalent call
		end
		callback(current)
	end, { callback })

	local commitSelection = React.useCallback(function(p: number)
		commitRow(p)
	end, {})

	local interceptSend = React.useCallback(function(_, flag: boolean)
		if not flag then
			return false
		end
		local current = ref.current
		if not current.activated or #current.rows == 0 or current.selectedIndex < 1 then
			return false
		end
		return commitRow(current.selectedIndex)
	end, {})

	local dismiss = React.useCallback(function()
		setCurrent(options)
	end, {})

	local setSelectedIndex = React.useCallback(function(selectedIndex: number)
		setCurrent(function(data)
			return {
				activated = data.activated,
				sections = data.sections,
				rows = data.rows,
				selectedIndex = math.clamp(selectedIndex, 1, math.max(1, #data.rows)),
				keyboardIndex = data.keyboardIndex,
			}
		end)
	end, {})

	local renderEntry = React.useCallback(function(p, flag: boolean)
		local entry = ref3.current[p.sourceId]
		if entry == nil then
			return nil
		end
		return entry.renderEntry(p.item, flag)
	end, {})

	local current4 = indexSources(current) -- inferred equivalent call

	if ref4.current ~= current then
		ref4.current = current
		if current3.activated then
			setCurrent(options)
		end
	end
	ref2.current = current
	ref3.current = current4

	return {
		isOpen = current3.activated and #current3.rows > 0,
		results = current3.rows,
		selectedIndex = current3.selectedIndex,
		keyboardIndex = current3.keyboardIndex,
		renderEntry = renderEntry,
		onTextChanged = onTextChanged,
		setSelectedIndex = setSelectedIndex,
		commitSelection = commitSelection,
		interceptSend = interceptSend,
		dismiss = dismiss,
	}
end

return useAutocompleteSources
local SduiSharedContent = script:FindFirstAncestor("SduiSharedContent")
local parent = SduiSharedContent.Parent

local React = require(parent.React)

local function getDelimiter(delimiter: string?): string? -- 1 equivalent call inferred from this helper
	if delimiter == nil or delimiter == "" then
		return " "
	end
	return delimiter
end

local function getRevealInterval(revealInterval: number?): number -- 1 equivalent call inferred from this helper
	if revealInterval == nil then
		return 0.05
	end
	return math.max(revealInterval, 0)
end

local function shouldRenderDelimiter(removeDelimiter: boolean?): boolean -- 1 equivalent call inferred from this helper
	return not removeDelimiter
end

local function getTagName(text: string, flag: boolean) -- 1 equivalent call inferred from this helper
	local pattern = flag and "^<%s*/%s*([%w]+)" or "^<%s*([%w]+)"
	return string.match(text, pattern)
end

local function isSelfClosingTag(text: string, tagName: string?): boolean -- 1 equivalent call inferred from this helper
	return tagName == "br" or string.match(text, "/%s*>$") ~= nil
end

local function removeLastMatchingTag(tagNames, tagName: string)
	for i = #tagNames, 1, -1 do
		if tagNames[i] == tagName then
			table.remove(tagNames, i)
			return
		end
	end
end

local function buildBalancedText(list, list2) -- 1 equivalent call inferred from this helper
	local text = table.concat(list)
	for i = #list2, 1, -1 do
		text ..= `</{list2[i]}>`
	end
	return text
end

local function appendFrame(list, list2, tagNames) -- 2 equivalent calls inferred from this helper
	local balancedText = buildBalancedText(list2, tagNames) -- inferred equivalent call
	if balancedText ~= list[#list] then
		table.insert(list, balancedText)
	end
end

local function buildRevealTextFrames(text: string?, delimiter: string?, richText: boolean?, removeDelimiter: boolean?)
	if text == nil or text == "" then
		return { text or "" }
	end
	local delimiter2 = getDelimiter(delimiter) -- inferred equivalent call
	local list = {}
	local list2 = {}
	local tagNames = {}
	local flag = false
	local v = 1
	local len = #text
	local len2 = #delimiter2

	while v <= len do
		local flag2 = false

		if len2 > 0 and string.sub(text, v, v + len2 - 1) == delimiter2 then
			if flag then
				appendFrame(list, list2, tagNames) -- inferred equivalent call
				flag = false
			end
			if shouldRenderDelimiter(removeDelimiter) then -- inferred equivalent call
				table.insert(list2, delimiter2)
			end
			v += len2
			flag2 = true
		elseif richText and string.sub(text, v, v) == "<" then
			local start = string.find(text, ">", v, true)
			if start then
				local text2 = string.sub(text, v, start)
				table.insert(list2, text2)

				local flag3 = string.sub(text2, 1, 2) == "</"
				local tagName = getTagName(text2, flag3) -- inferred equivalent call
				if tagName then
					if flag3 then
						removeLastMatchingTag(tagNames, tagName)
					elseif not isSelfClosingTag(text2, tagName) then -- inferred equivalent call
						table.insert(tagNames, tagName)
					end
				end

				v = start + 1
				flag2 = true
			end
		end

		if not flag2 then
			table.insert(list2, string.sub(text, v, v))
			flag = true
			v += 1
		end
	end
	appendFrame(list, list2, tagNames) -- inferred equivalent call

	return list
end

local function useRevealText(data)
	local text = data.text
	local delimiter = data.delimiter
	local removeDelimiter = data.removeDelimiter
	local richText = data.richText
	local revealInterval = data.revealInterval

	local revealTextFrames = React.useMemo(function()
		return buildRevealTextFrames(text, delimiter, richText, removeDelimiter)
	end, { text, delimiter, richText, removeDelimiter })
	local revealInterval2 = getRevealInterval(revealInterval) -- inferred equivalent call
	local state, setState = React.useState(if revealInterval2 == 0 then revealTextFrames[#revealTextFrames] else revealTextFrames[1])

	React.useEffect(function()
		local thread = task.spawn(function()
			if revealInterval2 == 0 then
				setState(revealTextFrames[#revealTextFrames])
				return
			end

			setState(revealTextFrames[1])

			for i = 2, #revealTextFrames do
				task.wait(revealInterval2)
				setState(revealTextFrames[i])
			end
		end)

		return function()
			task.cancel(thread)
		end
	end, { revealTextFrames, revealInterval2 })

	return state
end

return useRevealText
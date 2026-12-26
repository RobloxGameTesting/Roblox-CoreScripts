local Markdown = script:FindFirstAncestor("Markdown")
local parent = Markdown.Parent
local Children = require(script.Parent.Children)
local CommonMark = require(parent.CommonMark)
local ListMarkers = require(script.Parent.ListMarkers)
local PlainText = require(script.Parent.PlainText)
local Registry = require(script.Parent.Registry)
local RendererNodes = require(script.Parent.RendererNodes)
local TableKind = require(script.Parent.Tables.TableKind)
local Types = require(Markdown.Types)

local v = table.freeze({})

local function codeLines(literal: string?) -- 1 equivalent call inferred from this helper
	local literal2 = literal or ""
	if string.sub(literal2, -1) == "\n" then
		literal2 = string.sub(literal2, 1, -2)
	end
	return string.split(literal2, "\n")
end

local function tableRows(registry, block)
	local texts = {}
	local firstChild = block:getFirstChild()
	while firstChild ~= nil do
		local firstChild2 = firstChild:getFirstChild()
		while firstChild2 ~= nil do
			local texts2 = {}
			local v = false
			local firstChild3 = firstChild2:getFirstChild()
			while firstChild3 ~= nil do
				local text = string.gsub(PlainText(registry, firstChild3), "\n", " ")
				v = v or text ~= ""
				table.insert(texts2, (string.gsub(text, "|", "\\|")))
				firstChild3 = firstChild3:getNext()
			end
			if v then
				table.insert(texts, table.concat(texts2, " | "))
			end
			firstChild2 = firstChild2:getNext()
		end
		firstChild = firstChild:getNext()
	end
	return texts
end

local function pushInOrder(stack, list) -- 3 equivalent calls inferred from this helper
	for i = #list, 1, -1 do
		table.insert(stack, list[i])
	end
end

local function beginLine(state, entry)
	local out = state._out
	local state2 = { entry = entry, mark = #out.children, startedBefore = state._startedLine, contentStart = 0 }
	if state._startedLine then
		RendererNodes.append(out, "BREAK")
		if entry.separator == "paragraph" then
			RendererNodes.append(out, "BREAK")
		end
	end
	state._startedLine = true
	if entry.prefix ~= nil then
		RendererNodes.appendText(out, entry.prefix)
	end
	state2.contentStart = if entry.prefix ~= nil then state2.mark else #out.children
	return state2
end

local function endLine(state, data) -- 8 equivalent calls inferred from this helper
	local children = state._out.children
	if #children > data.contentStart then
		state._drew[data.entry.top] = true
		return
	end
	for i = #children, data.mark + 1, -1 do
		children[i] = nil
	end
	state._startedLine = data.startedBefore
end

local FlattenBlocks = {}

function FlattenBlocks.start(units, out, registry, drop)
	local stack = {}
	local list = {}
	for top, unit in units do
		table.insert(list, { unit = unit, separator = "paragraph", level = 0, top = top })
	end
	pushInOrder(stack, list) -- inferred equivalent call
	return {
		_units = units,
		_out = out,
		_registry = registry,
		_drop = drop or v,
		_stack = stack,
		_startedLine = #out.children > 0,
		_drew = {},
		_openLine = nil,
	}
end

function FlattenBlocks.resume(self)
	local openLine = self._openLine
	if openLine ~= nil then
		self._openLine = nil
		endLine(self, openLine) -- inferred equivalent call
	end
	local out = self._out
	local stack = self._stack
	while #stack > 0 do
		local entry = table.remove(stack)
		local block = entry.unit.block
		local kind = if block ~= nil then block.kind else nil
		if block == nil then
			self._openLine = beginLine(self, entry)
			return entry.unit.inlines or {}, nil
		elseif not self._drop[block.kind] then
			if kind == "Paragraph" or kind == "Heading" then
				self._openLine = beginLine(self, entry)
				return nil, block
			elseif kind == "FencedCodeBlock" or kind == "IndentedCodeBlock" then
				local data = beginLine(self, entry)
				for i, line in codeLines(block.literal) do -- inferred equivalent call
					if i > 1 then
						RendererNodes.append(out, "BREAK")
					end
					if line ~= "" then
						RendererNodes.appendText(out, line)
					end
				end
				endLine(self, data) -- inferred equivalent call
			elseif kind == "HtmlBlock" then
				local data = beginLine(self, entry)
				local literal = block.literal
				if literal ~= nil and literal ~= "" then
					RendererNodes.appendText(out, literal)
				end
				endLine(self, data) -- inferred equivalent call
			elseif kind == TableKind.TableBlock then
				local currentEntry = entry
				local flag = false
				for _, row in tableRows(self._registry, block) do
					local data = beginLine(self, currentEntry)
					RendererNodes.appendText(out, row)
					endLine(self, data) -- inferred equivalent call
					if not flag then
						flag = true
						currentEntry = table.clone(entry)
						currentEntry.separator = "line"
						currentEntry.prefix = nil
					end
				end
				if not flag then
					endLine(self, beginLine(self, entry)) -- inferred equivalent call
				end
			elseif kind == "ThematicBreak" then
				local data = beginLine(self, entry)
				RendererNodes.appendText(out, "---")
				endLine(self, data) -- inferred equivalent call
			elseif kind == "BulletList" or kind == "OrderedList" then
				local separator = entry.separator
				if entry.prefix ~= nil then
					endLine(self, beginLine(self, entry)) -- inferred equivalent call
					separator = "line"
				end
				local text = string.rep("  ", entry.level)
				local bulletPrefix = ListMarkers.bulletPrefix(block)
				local result = ListMarkers.startNumber(block)
				local list = {}
				for _, unit in Children.units(block, self._registry, true) do
					local prefix
					if unit.block ~= nil and unit.block.kind == "ListItem" then
						if result == nil then
							prefix = text .. bulletPrefix
						else
							prefix = `{text}{ListMarkers.orderedPrefix(result)}. `
							result += 1
						end
					end
					local separator2 = if #list == 0 then separator else "line"
					table.insert(list, {
						unit = unit,
						separator = separator2,
						prefix = prefix,
						level = entry.level,
						top = entry.top,
					})
				end
				pushInOrder(stack, list) -- inferred equivalent call
			else
				local units = Children.units(block, self._registry, false)
				if #units == 0 then
					endLine(self, beginLine(self, entry)) -- inferred equivalent call
				end
				local level = if kind == "ListItem" then entry.level + 1 else entry.level
				local text = kind == "ListItem" and "line" or "paragraph"
				local list = {}
				for k, unit in units do
					table.insert(list, {
						unit = unit,
						separator = if k == 1 then entry.separator else text,
						prefix = if k == 1 then entry.prefix else nil,
						level = level,
						top = entry.top,
					})
				end

				pushInOrder(stack, list) -- inferred equivalent call
			end
		end
	end

	return nil, nil
end

function FlattenBlocks.drawnUnits(self)
	local units = {}
	for k, unit in self._units do
		if self._drew[k] then
			table.insert(units, unit)
		end
	end
	return units
end

return FlattenBlocks
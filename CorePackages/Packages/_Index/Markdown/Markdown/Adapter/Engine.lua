local Markdown = script:FindFirstAncestor("Markdown")
local parent = Markdown.Parent
local AdapterTypes = require(script.Parent.AdapterTypes)
local Children = require(script.Parent.Children)
local CommonMark = require(parent.CommonMark)
local FlattenBlocks = require(script.Parent.FlattenBlocks)
local Passes = require(script.Parent.Passes)
local PlainText = require(script.Parent.PlainText)
local Registry = require(script.Parent.Registry)
local RendererNodes = require(script.Parent.RendererNodes)
local Types = require(Markdown.Types)

local function newToken(p) -- 5 equivalent calls inferred from this helper
	p.lastToken += 1
	return p.lastToken
end

local function append(p, key, p2: string, p3)
	local result = RendererNodes.append(key, p2, p3)
	if not RendererNodes.isInline(result) then
		p.depths[result] = (p.depths[key] or 0) + 1
		if Passes.isDroppable(p2) then
			p.droppable[result] = key
		end
	end
	return result
end

local function emitText(state, p, kind: string, lastTextToken: number)
	if kind == "" then
		return
	end
	local lastText = state.lastText
	if lastText ~= nil and state.lastTextToken == lastTextToken and state.registry.passes.mergeText then
		local children = p.children
		if children[#children] == lastText then
			local textPart = state.textParts[lastText]
			if textPart == nil then
				state.textParts[lastText] = { lastText.text, kind }
			else
				table.insert(textPart, kind)
			end
			return
		end
	end
	state.lastText = RendererNodes.appendText(p, kind)
	state.lastTextToken = lastTextToken
end

local function inlineChainFrame(cursor, into, token: number, depth: number) -- 5 equivalent calls inferred from this helper
	return { kind = "inlines", into = into, cursor = cursor, index = 0, token = token, depth = depth }
end

local function hasBlockChild(node): boolean -- 1 equivalent call inferred from this helper
	local firstChild = node:getFirstChild()
	while firstChild ~= nil do
		if firstChild.isBlock then
			return true
		end
		firstChild = firstChild:getNext()
	end
	return false
end

local function childrenFrame(p, node, into, p2: number?, p3: number)
	if RendererNodes.holdsBlocks(into) then
		return { kind = "units", into = into, units = Children.units(node, p.registry, false), index = 0 }
	elseif RendererNodes.isInline(into) or not hasBlockChild(node) then -- inferred equivalent call
		return inlineChainFrame(node:getFirstChild(), into, p2 or newToken(p), p.depths[into] or p3) -- inferred equivalent call
	end

	return {
		kind = "flatten",
		into = into,
		node = node,
		index = 0,
		inlineOnly = p.registry.blockInText == "drop",
	}
end

local class = {}
class.__index = class

local function newContext(run, parent, token: number?, depth: number) -- 1 equivalent call inferred from this helper
	return setmetatable({
		parent = parent,
		depth = depth,
		isFirstTopLevel = parent == run.root and #parent.children == 0,
		options = run.options,
		_run = run,
		_token = token,
		_pending = nil,
		_closed = false,
	}, class)
end

local function schedule(state, p) -- 4 equivalent calls inferred from this helper
	if state._closed then
		error("An adapter context schedules work only while its handler runs")
	end
	local pending = state._pending
	if pending == nil then
		state._pending = { p }
	else
		table.insert(pending, p)
	end
end

local function tokenOf(state) -- 2 equivalent calls inferred from this helper
	local token = state._token
	if token ~= nil then
		return token
	end
	local token2 = newToken(state._run) -- inferred equivalent call
	state._token = token2
	return token2
end

function class:block(p: string, p2)
	return append(self._run, self.parent, p, p2)
end

function class:append(p, p2: string, p3)
	return append(self._run, p, p2, p3)
end

function class:text(p: string)
	if RendererNodes.holdsBlocks(self.parent) then
		error(`ctx:text needs an inline target, not {self.parent.name}`)
	end
	emitText(self._run, self.parent, p, tokenOf(self)) -- inferred equivalent call
end

function class:adaptChildrenOf(node, p)
	schedule(self, childrenFrame(self._run, node, p or self.parent, self._token, self.depth)) -- inferred equivalent call
end

function class:adaptInlinesOf(object, into)
	schedule(self, inlineChainFrame(object:getFirstChild(), into, tokenOf(self), self._run.depths[into] or self.depth)) -- inferred equivalent call
end

function class.flatten(state, node, into, options)
	schedule(state, { kind = "flatten", into = into, node = node, options = options, index = 0 }) -- inferred equivalent call
end

function class:childrenOf(object)
	local v = object:getFirstChild()
	return function()
		local v2 = v
		if v2 ~= nil then
			v = v2:getNext()
		end
		return v2
	end
end

function class:plainText(p)
	return PlainText(self._run.registry, p)
end

function class:gap(kind, node)
	local gap = { kind = kind, node = node }
	table.insert(self._run.gaps, gap)
end

function class:_units(p, flag: boolean)
	return Children.units(p, self._run.registry, flag)
end

function class._flattenUnits(state, units, into, options, node)
	schedule(state, { kind = "flatten", into = into, units = units, options = options, node = node, index = 0 }) -- inferred equivalent call
end

local function callHandler(run, handler, p, into, token: number?, depth: number)
	local context = newContext(run, into, token, depth) -- inferred equivalent call
	handler(p, context)
	context._closed = true
	local pending = context._pending
	if pending ~= nil then
		for i = #pending, 1, -1 do
			table.insert(run.stack, pending[i])
		end
	end
end

local function adaptUnit(run, unit, into)
	local block = unit.block
	if block == nil then
		local into2 = append(run, into, "PARAGRAPH")
		table.insert(run.stack, {
			kind = "inlines",
			into = into2,
			list = unit.inlines,
			index = 0,
			token = newToken(run), -- inferred equivalent call
			depth = run.depths[into2],
		})
		return
	end
	local registry = run.registry
	local unknownBlock = registry.block[block.kind] or registry.unknownBlock
	if unknownBlock.form == "as" then
		local attributes = if unknownBlock.attributes ~= nil then unknownBlock.attributes(block) else nil
		local into2 = append(run, into, unknownBlock.as, attributes)
		table.insert(run.stack, childrenFrame(run, block, into2, nil, run.depths[into2]))
	elseif unknownBlock.form == "handler" then
		callHandler(run, unknownBlock.handler, block, into, nil, run.depths[into] or 0)
	end
end

local function adaptInline(state, object, data)
	local registry = state.registry
	local unknownInline = registry.inline[object.kind] or registry.unknownInline
	local form = unknownInline.form
	local into = data.into
	local token = data.token
	if form == "text" then
		emitText(state, into, unknownInline.text(object), token)
	elseif form == "style" then
		local into2 = append(state, into, "STYLED_TEXT", { style = unknownInline.style })
		local firstChild = object:getFirstChild()
		if firstChild ~= nil then
			table.insert(state.stack, inlineChainFrame(firstChild, into2, token, data.depth)) -- inferred equivalent call
		end
	elseif form == "children" then
		local firstChild = object:getFirstChild()
		if firstChild ~= nil then
			table.insert(state.stack, inlineChainFrame(firstChild, into, token, data.depth)) -- inferred equivalent call
		end
	elseif form == "handler" then
		callHandler(state, unknownInline.handler, object, into, token, data.depth)
	end
end

local v = table.freeze({})

local function startFlatten(p, state)
	local options = state.options or v
	local units = state.units or Children.units(state.node, p.registry, false)
	local except = options.except
	local currentUnits = units
	if except ~= nil or state.inlineOnly then
		local units2 = {}
		local afterExcept = {}
		local flag = false
		for _, unit in units do
			if except ~= nil and unit.block == except then
				flag = true
			elseif not state.inlineOnly or unit.block == nil then
				table.insert(units2, unit)
				afterExcept[unit] = flag
			end
		end
		currentUnits = units2
		state.afterExcept = afterExcept
	end
	state.flattening = FlattenBlocks.start(currentUnits, state.into, p.registry, options.drop)
end

local function finishFlatten(p, data)
	local gap = (data.options or v).gap
	if gap == nil then
		return
	end
	local drawnUnits = FlattenBlocks.drawnUnits(data.flattening)
	local v2 = #drawnUnits > 1 or #drawnUnits == 1 and not Children.isParagraphLike(drawnUnits[1])
	local afterExcept = data.afterExcept
	if afterExcept ~= nil then
		for _, drawnUnit in drawnUnits do
			v2 = v2 or afterExcept[drawnUnit] == true
		end
	end
	if v2 then
		local gap2 = { kind = gap, node = data.node }
		table.insert(p.gaps, gap2)
	end
end

local function stepFlatten(data, data2)
	if data2.flattening == nil then
		startFlatten(data, data2)
	end
	local list, err = FlattenBlocks.resume(data2.flattening)
	if list == nil and err == nil then
		table.remove(data.stack)
		finishFlatten(data, data2)
		return
	end
	local into = data2.into
	local depth = data.depths[into] or 0
	if list ~= nil then
		table.insert(data.stack, {
			kind = "inlines",
			into = into,
			list = list,
			index = 0,
			token = newToken(data), -- inferred equivalent call
			depth = depth,
		})
	else
		table.insert(data.stack, inlineChainFrame(err:getFirstChild(), into, newToken(data), depth)) -- inferred equivalent call
	end
end

local function drain(data)
	local stack = data.stack
	while #stack > 0 do
		local data2 = stack[#stack]
		local kind = data2.kind
		if kind == "units" then
			data2.index += 1
			local unit = data2.units[data2.index]
			if unit == nil then
				table.remove(stack)
			else
				adaptUnit(data, unit, data2.into)
			end
		elseif kind == "inlines" then
			local v
			local list = data2.list
			if list ~= nil then
				data2.index += 1
				v = list[data2.index]
			else
				v = data2.cursor
				if v ~= nil then
					data2.cursor = v:getNext()
				end
			end
			if v == nil then
				stack[#stack] = nil
			else
				adaptInline(data, v, data2)
			end
		else
			stepFlatten(data, data2)
		end
	end
end

local Engine = {}

local v2 = table.freeze({})

function Engine.adapt(registry, node, options)
	local rendererNodes = RendererNodes.create("ROOT")
	rendererNodes.index = 1
	rendererNodes.offset = 1
	local data = {
		registry = registry,
		root = rendererNodes,
		stack = {},
		gaps = {},
		options = options or v2,
		lastText = nil,
		lastTextToken = 0,
		textParts = {},
		droppable = {},
		depths = { [rendererNodes] = 0 },
		lastToken = 0,
	}
	table.insert(data.stack, childrenFrame(data, node, rendererNodes, nil, 0))
	drain(data)
	Passes.finish(data.textParts, data.droppable, registry.passes)
	return rendererNodes, data.gaps
end

return Engine
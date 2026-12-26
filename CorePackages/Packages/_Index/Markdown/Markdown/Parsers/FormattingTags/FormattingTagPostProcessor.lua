local Markdown = script:FindFirstAncestor("Markdown")
local parent = Markdown.Parent
local CommonMark = require(parent.CommonMark)
local FormattingTag = require(script.Parent.FormattingTag)

local TAGS = FormattingTag.TAGS

local FormattingTagPostProcessor = {}
FormattingTagPostProcessor.__index = FormattingTagPostProcessor

function FormattingTagPostProcessor.new(maxNesting: number?)
	return setmetatable({ _maxNesting = maxNesting }, FormattingTagPostProcessor)
end

local function tagOf(p) -- 1 equivalent call inferred from this helper
	if p.kind == "FormattingTagText" or p.kind == "HtmlInline" then
		return TAGS[p.literal]
	end
	return nil
end

local function containersTopDown(key)
	local result = {}
	local result2 = { [key] = 0 }
	local firstChilds = { key }
	while #firstChilds > 0 do
		local v = table.remove(firstChilds)
		if v:getFirstChild() ~= nil then
			table.insert(result, v)
			local firstChild = v:getFirstChild()
			while firstChild do
				result2[firstChild] = result2[v] + (firstChild.isBlock and 0 or 1)
				table.insert(firstChilds, firstChild)
				firstChild = firstChild:getNext()
			end
		end
	end
	return result, result2
end

local function wrap(object, object2, name, dict, p: number?): boolean
	local maxValue = 0
	local nextNode = object:getNext()
	while nextNode ~= object2 do
		maxValue = math.max(maxValue, dict[nextNode] or 0)
		nextNode = nextNode:getNext()
	end
	if p ~= nil and maxValue >= p then
		return false
	end

	local formattingTag = FormattingTag.new(name)
	object:insertBefore(formattingTag)
	local nextNode2 = object:getNext()
	while nextNode2 ~= object2 do
		local nextNode3 = nextNode2:getNext()
		formattingTag:appendChild(nextNode2)
		nextNode2 = nextNode3
	end
	object:unlink()
	object2:unlink()
	dict[formattingTag] = maxValue + 1
	return true
end

local function pairChildren(object, p, p2: number?)
	local list = {}
	local names = {}
	local dict = { b = {}, i = {}, u = {}, s = {} }

	local firstChild = object:getFirstChild()
	while firstChild ~= nil do
		local nextNode = firstChild:getNext()
		local result = tagOf(firstChild) -- inferred equivalent call

		if result ~= nil then
			local list2 = dict[result.name]
			if not result.closing then
				table.insert(list, firstChild)
				table.insert(names, result.name)
				table.insert(list2, #list)
			else
				local limit = list2[#list2]
				if limit ~= nil then
					local item = list[limit]
					for i = #list, limit, -1 do
						table.remove(dict[names[i]])
						list[i] = nil
						names[i] = nil
					end
					if not wrap(item, firstChild, result.name, p, p2) then
						for i = #list, 1, -1 do
							table.remove(dict[names[i]])
							list[i] = nil
							names[i] = nil
						end
					end
				end
			end
		end
		firstChild = nextNode
	end
end

function FormattingTagPostProcessor:process(p)
	local dict = {}
	local result, result2 = containersTopDown(p)
	local maxNesting = self._maxNesting
	for i = #result, 1, -1 do
		local object = result[i]

		local v = if maxNesting ~= nil then maxNesting - result2[object] else nil
		pairChildren(object, dict, v)
		if not object.isBlock then
			local maxValue = 0
			local firstChild = object:getFirstChild()
			while firstChild ~= nil do
				maxValue = math.max(maxValue, dict[firstChild] or 0)
				firstChild = firstChild:getNext()
			end
			dict[object] = maxValue + 1
		end
	end
	return p
end

return FormattingTagPostProcessor
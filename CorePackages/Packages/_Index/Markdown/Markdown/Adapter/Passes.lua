local Markdown = script:FindFirstAncestor("Markdown")
local Registry = require(script.Parent.Registry)
local RendererNodes = require(script.Parent.RendererNodes)
local Types = require(Markdown.Types)

local set = table.freeze({ QUOTE = true })

local Passes = {}

function Passes.isDroppable(key: string): boolean
	return set[key] == true
end

function Passes.finish(items, items2, p)
	for k, list in items do
		k.text = table.concat(list)
	end
	if not p.dropEmpty then
		return
	end
	local set = {}
	local set2 = {}
	for k, item in items2 do
		if #k.children == 0 then
			set[k] = true
			set2[item] = true
		end
	end
	for k in set2 do
		local children = k.children
		local index = 0
		for i = 1, #children do
			local child = children[i]
			if not set[child] then
				index += 1
				children[index] = child
				child.index = index
				child.offset = RendererNodes.offsetAt(k, child, index)
			end
		end
		for i = #children, index + 1, -1 do
			children[i] = nil
		end
	end
end

return Passes
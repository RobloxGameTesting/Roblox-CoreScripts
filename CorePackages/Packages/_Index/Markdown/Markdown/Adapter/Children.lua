local Markdown = script:FindFirstAncestor("Markdown")
local parent = Markdown.Parent
local CommonMark = require(parent.CommonMark)
local Registry = require(script.Parent.Registry)

local Children = {}

function Children.units(object, p, flag: boolean)
	local result = {}
	local inlines
	local function flushRun() -- 3 equivalent calls inferred from this helper
		if inlines ~= nil then
			table.insert(result, { inlines = inlines })
			inlines = nil
		end
	end

	local blocks = { object:getFirstChild() }
	local count = 1
	while count > 0 do
		local block = blocks[count]
		if block == nil then
			blocks[count] = nil
			count -= 1
			flushRun() -- inferred equivalent call
		else
			blocks[count] = block:getNext()
			if block.isBlock then
				local kind = flag and block.kind == "ListItem" and "handler"
					or (p.block[block.kind] or p.unknownBlock).form
				if kind == "drop" then
				elseif kind == "children" then
					flushRun() -- inferred equivalent call
					count += 1
					blocks[count] = block:getFirstChild()
				else
					flushRun() -- inferred equivalent call

					table.insert(result, { block = block })
				end
			elseif inlines == nil then
				inlines = { block }
			else
				table.insert(inlines, block)
			end
		end
	end

	return result
end

function Children.isList(p): boolean
	local block = p.block
	return block ~= nil and (block.kind == "BulletList" or block.kind == "OrderedList")
end

function Children.isParagraphLike(p): boolean
	local block = p.block
	return block == nil or block.kind == "Paragraph"
end

return Children
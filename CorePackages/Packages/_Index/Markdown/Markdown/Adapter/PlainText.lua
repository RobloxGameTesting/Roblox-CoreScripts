local Markdown = script:FindFirstAncestor("Markdown")

local parent = Markdown.Parent
local CommonMark = require(parent.CommonMark)

local Registry = require(script.Parent.Registry)

return function(p, object): string
	local list = {}
	local firstChild = object:getFirstChild()
	while firstChild ~= nil do
		local unknownInline = p.inline[firstChild.kind] or p.unknownInline
		local flag = false
		if unknownInline.form == "text" then
			table.insert(list, unknownInline.text(firstChild))
		elseif unknownInline.form ~= "drop" then
			local v = firstChild.kind == "HardLineBreak" and "\n" or firstChild.literal
			if type(v) == "string" then
				table.insert(list, v)
			end
			flag = true
		end
		local firstChild2 = if flag then firstChild:getFirstChild() else nil
		if firstChild2 ~= nil then
			firstChild = firstChild2
		else
			local currentFirstChild = firstChild
			while currentFirstChild ~= object and currentFirstChild:getNext() == nil do
				currentFirstChild = currentFirstChild:getParent()
			end
			firstChild = if currentFirstChild ~= object then currentFirstChild:getNext() else nil
		end
	end
	return table.concat(list)
end
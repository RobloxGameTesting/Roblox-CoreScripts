local InlineRichText = script:FindFirstAncestor("InlineRichText")
local parent = InlineRichText.Parent
local Types = require(InlineRichText.Types)
local result = require(InlineRichText.Logger):new(script.Name)

local Cryo = require(parent.Cryo)
local NodeConfig = require(InlineRichText.NodeConfig)
local NodeStack = require(InlineRichText.Parser.NodeStack)
local NodeType = require(InlineRichText.Enums.NodeType)
local TokenName = require(InlineRichText.Enums.TokenName)

local functions = {
	[TokenName.Text] = function(object, p, _)
		local result2 = object:peek()
		if not result2 or result2.type ~= NodeType.Plaintext then
			local _, v = object:pushDefault(NodeType.Plaintext)
			if not v then
				result:error("Failed to push default plaintext node to add text to")
				return nil
			end
		end

		local result3 = object:peek()
		result3.text = `{result3.text}{p.text}`
	end,

	[TokenName.Break] = function(object, _, _)
		local v, v2 = object:push({
			type = NodeType.InlineCustom,
			name = "BREAK",
			text = "",
			children = {},
			attributes = {},
		})
		local _, v3 = object:findAndClose("BREAK")
		if not v2 or not v3 then
			result:error("Failed to push break node")
			return nil
		end

		for _, v4 in Cryo.List.reverse(v) do
			local result2 = object:peek()
			local v5 = result2 and NodeConfig.getByNode(result2)
			if not v5 then
				break
			end

			if v5.children[v4.type] then
				local _, v6 = object:push(v4)
				if not v6 then
					result:error(`Failed to re-open node {v4.name} after break`)
					return nil
				end
			end
		end
	end,

	[TokenName.Open] = function(object, p, p2)
		local name = p2.TagAliases[p.text] or p.text
		local tagConfiguration = p2.TagConfigurations[name]
		if not tagConfiguration then
			result:error(`No configuration open tag name {name}`)
			return nil
		end
		name = tagConfiguration.OverrideName or name

		local _, v = object:push({
			type = tagConfiguration.NodeType,
			name = name,
			text = "",
			children = {},
			attributes = p.attributes,
		})
		if not v then
			result:error(`Failed to push open tag {name}`)
			return nil
		end
	end,

	[TokenName.Close] = function(object, p, p2)
		local v = p2.TagAliases[p.text] or p.text
		local tagConfiguration = p2.TagConfigurations[v]
		if not tagConfiguration then
			result:error(`No configuration close tag name {v}`)
			return nil
		end
		v = tagConfiguration.OverrideName or v

		local _, v2 = object:findAndClose(v)
		if not v2 then
			result:error(`Failed to find and close tag {v}`)
			return nil
		end
	end,
}

local function buildTree(items, p)
	local nodeStack = NodeStack.new()
	for _, item in items do
		local fn = functions[item.name]
		if fn then
			fn(nodeStack, item, p)
		else
			result:error(`No processor for token name {item.name}`)
		end
	end

	return nodeStack:buildRoot()
end

return buildTree
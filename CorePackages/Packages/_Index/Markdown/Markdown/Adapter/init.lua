local Markdown = script:FindFirstAncestor("Markdown")
local parent = Markdown.Parent
local AdapterTypes = require(script.AdapterTypes)
local CommonMark = require(parent.CommonMark)
local DefaultRules = require(script.DefaultRules)
local Engine = require(script.Engine)
local Registry = require(script.Registry)
local Rules = require(script.Rules)
local Types = require(Markdown.Types)

local Adapter = {}

Adapter.Rules = Rules

function Adapter.build(options)
	local result = Registry.build(DefaultRules.register, options or {})
	return table.freeze({
		toRendererAst = function(a, b)
			return Engine.adapt(result, a, b)
		end,
	})
end

return Adapter
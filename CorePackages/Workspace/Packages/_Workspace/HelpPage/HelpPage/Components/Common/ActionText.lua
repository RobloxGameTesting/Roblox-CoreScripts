local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Text = Foundation.Text
local escapeRichText = require(Package.Utils.escapeRichText)
local useLocalizedLabels = require(Package.Hooks.useLocalizedLabels)

local memo = React.memo(function(props)
	local actionLabels = props.actionLabels
	local labels = {}
	for i, actionLabel in ipairs(actionLabels) do
		labels[tostring(i)] = actionLabel.label
	end
	local localizedLabels = useLocalizedLabels(labels)
	local texts = {}
	for i, actionLabel in ipairs(actionLabels) do
		local localizedLabel = localizedLabels[tostring(i)]
		local text = escapeRichText(localizedLabel)
		if actionLabel.disabled then
			text = '<font transparency="0.5">' .. text .. "</font>"
		end
		table.insert(texts, text)
	end
	local tag = {
		["size-full-0 auto-y text-wrap"] = true,
		["text-label-small"] = props.textVariant == "label-small",
		["text-title-large"] = props.textVariant ~= "label-small",
	}

	return React.createElement(Text, {
		tag = tag,
		Text = table.concat(texts, " / "),
		RichText = true,
		TextXAlignment = props.textXAlignment or Enum.TextXAlignment.Center,
		LayoutOrder = props.LayoutOrder,
		testId = props.testId,
	})
end)

return memo
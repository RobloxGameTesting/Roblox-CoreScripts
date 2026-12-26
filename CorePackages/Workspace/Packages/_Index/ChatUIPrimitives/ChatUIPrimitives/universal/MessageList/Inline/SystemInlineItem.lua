local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent
local React = require(parent.React)
local Signals = require(parent.Signals)

local SystemContentModel = require(script.Parent.Parent.Parent.ContentKinds.System.SystemContentModel)
local SystemInline = require(script.Parent.Parent.Parent.ContentKinds.System.SystemInline)
local SystemTypes = require(script.Parent.Parent.Parent.ContentKinds.System.SystemTypes)
local groupMessages = require(script.Parent.Parent.groupMessages)

local function SystemInlineItem(props)
	local itemSignal = props.itemSignal
	local getContent = React.useMemo(function()
		return function(p)
			local content = itemSignal(p).message.contents[1]
			return if content ~= nil then SystemContentModel.getDetail(content) else nil
		end
	end, { itemSignal })

	return React.createElement(SystemInline, { getContent = getContent })
end

return SystemInlineItem
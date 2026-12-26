local Foundation = script:FindFirstAncestor("Foundation")

local IconSize = require(Foundation.Enums.IconSize)
local InputSize = require(Foundation.Enums.InputSize)
local Types = require(Foundation.Components.Types)
local composeStyleVariant = require(Foundation.Utility.composeStyleVariant)

local v = { tag = "text-align-x-left" }
local v2 = {
	container = { tag = "col size-full-0 auto-y" },
	content = { tag = "row align-y-top size-full-0 auto-y" },
	leading = { tag = "row align-y-top fill auto-y" },
	stack = { tag = "col fill auto-y" },
	message = v,
	link = v,
}

local v3 = { tag = "size-full-0 auto-y" }
local dict = {
	[false] = {
		message = { tag = "fill auto-y" },
		link = { tag = "auto-xy" },
		linkContainer = { tag = "auto-xy" },
	},
	[true] = {
		message = v3,
		link = {
			tag = v3.tag,
			padding = {},
		},
		linkContainer = v3,
	},
}

local function useInternalNoticeVariantsProps(data, flag: boolean, flag2: boolean)
	local v = { tag = flag2 and "text-truncate-end" or "text-wrap" }

	local v4 = { tag = data.leading.gap }
	local stack = { tag = data.stack.gap }

	local v5
	if flag then
		v5 = {
			content = v4,
			stack = stack,
		}
	else
		v5 = {
			content = { tag = data.content.gap },
			leading = v4,
			stack = stack,
		}
	end

	return (composeStyleVariant(v2, data, v5, dict[flag], {
		message = v,
		link = v,
	}))
end

return useInternalNoticeVariantsProps
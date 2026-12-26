local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local DialogSize = require(Foundation.Enums.DialogSize)

local getResponsiveSize = require(script.Parent.getResponsiveSize)
local useOverlay = require(Foundation.Providers.Overlay.useOverlay)
local useTokens = require(Foundation.Providers.Style.useTokens)

local DialogContext = require(script.Parent.DialogContext)

local function DialogProvider(props)
	local overlay = useOverlay()
	local tokens = useTokens()

	local responsiveSize, setResponsiveSize = React.useState(function()
		if overlay then
			return getResponsiveSize(overlay.AbsoluteSize.X, props.size, tokens)
		end

		return props.responsiveSize or props.size
	end)

	local hasHeroMedia, setHasHeroMedia = React.useState(props.hasHeroMedia)

	local ref = React.useRef(nil)
	local contentStartRef, setContentStartRef = React.useState(nil)

	local value = React.useMemo(
		function()
			return {
				size = props.size,
				responsiveSize = responsiveSize,
				setResponsiveSize = setResponsiveSize,
				hasHeroMedia = hasHeroMedia,
				setHasHeroMedia = setHasHeroMedia,
				testId = props.testId,
				closeAffordanceRef = ref,
				contentStartRef = contentStartRef,
				setContentStartRef = setContentStartRef,
			}
		end,
		{
			props.size,
			responsiveSize,
			hasHeroMedia,
			props.testId,
			contentStartRef,
		}
	)

	return React.createElement(DialogContext.Provider, { value = value }, props.children)
end

return DialogProvider
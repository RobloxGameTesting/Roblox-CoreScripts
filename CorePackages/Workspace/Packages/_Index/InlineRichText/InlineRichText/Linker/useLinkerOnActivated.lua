local InlineRichText = script:FindFirstAncestor("InlineRichText")
local parent = InlineRichText.Parent

local React = require(parent.React)

local useNavigateToWebview = require(InlineRichText.Linker.Behaviors.useNavigateToWebview)
local useInvokeLinkingProtocol = require(InlineRichText.Linker.Behaviors.useInvokeLinkingProtocol)
local useShowErrorToast = require(InlineRichText.Linker.Behaviors.useShowErrorToast)
local LinkBehavior = require(InlineRichText.Enums.LinkBehavior)
local result = require(InlineRichText.Logger):new(script.Name)

local Types = require(InlineRichText.Types)

local function useLinkerOnActivated(p)
	local navigateToWebview = useNavigateToWebview()
	local invokeLinkingProtocol = useInvokeLinkingProtocol()
	local showErrorToast = useShowErrorToast({ errorToastTextOverride = p.errorToastTextOverride })

	local byLinkBehavior = {
		[LinkBehavior.Webview] = navigateToWebview,
		[LinkBehavior.LinkingProtocol] = invokeLinkingProtocol,
		[LinkBehavior.ErrorToast] = showErrorToast,
	}

	return (React.useCallback(function(p)
		local fn = byLinkBehavior[p.linkBehavior]
		if fn then
			fn(p.url)
		else
			result:error(
				`Link activation failed with invalid link behavior: {p.linkBehavior}. This behavior is either invalid or doesn't support activation.`
			)
		end
	end, { byLinkBehavior }))
end

return useLinkerOnActivated
local BrowserService = game:GetService("BrowserService")

local ExecuteJavaScriptInWebView = {}

function ExecuteJavaScriptInWebView.Execute(a: string, b: string)
	BrowserService:ExecuteJavaScript(
		"(function() { CoreRobloxUtilities.hybridResponseService.injectNativeResponse(" .. a .. ", " .. b .. "); })();"
	)
end

return ExecuteJavaScriptInWebView
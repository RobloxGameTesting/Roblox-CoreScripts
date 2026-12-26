local InterstitialAdPlayer = script:FindFirstAncestor("InterstitialAdPlayer")
local parent = InterstitialAdPlayer.Parent

local BuilderIcons = require(parent.BuilderIcons)
local React = require(parent.React)

local FFlagLuaAppInterstitialAdBadgeAfterFonts = require(InterstitialAdPlayer.Flags.FFlagLuaAppInterstitialAdBadgeAfterFonts)

local list = { Enum.FontWeight.Regular, Enum.FontWeight.Medium, Enum.FontWeight.Bold }

local function useIconFontLoaded(callback)
	local state, setState = React.useState(false)
	React.useEffect(function()
		local textLabels = {}
		for _, key in BuilderIcons.IconVariant do
			local textLabel = Instance.new("TextLabel")
			textLabel.FontFace = BuilderIcons.Font[key]
			textLabel.Text = "x"
			table.insert(textLabels, textLabel)
		end
		if FFlagLuaAppInterstitialAdBadgeAfterFonts then
			for _, item in list do
				local textLabel = Instance.new("TextLabel")
				textLabel.FontFace = Font.new("rbxasset://fonts/families/BuilderSans.json", item)
				textLabel.Text = "x"
				table.insert(textLabels, textLabel)
			end
		end
		local flag = true
		local function stopWaiting() -- 1 equivalent call inferred from this helper
			if flag then
				setState(true)
			end
		end
		task.spawn(function()
			pcall(callback, textLabels)
			for _, textLabel in textLabels do
				textLabel:Destroy()
			end
			stopWaiting() -- inferred equivalent call
		end)
		local thread = task.delay(2, stopWaiting)
		return function()
			flag = false
			task.cancel(thread)
		end
	end, { callback })
	return state
end

return useIconFontLoaded
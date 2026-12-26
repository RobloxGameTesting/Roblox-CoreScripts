local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local Roact = require(parent4.Roact)
local BuilderIcons = require(parent4.BuilderIcons)
local uiblox = BuilderIcons.Migration.uiblox
local Foundation = require(parent4.Foundation)
local useTokens = Foundation.Hooks.useTokens
local useTextSizeOffset = Foundation.Hooks.useTextSizeOffset
local scaleSliceToResolution = require(parent3.App.ImageSet.scaleSliceToResolution)
local ImagesInverse = require(parent3.App.ImageSet.ImagesInverse)
local getBuilderIconElement = require(parent.getBuilderIconElement)

return function(p, p2)
	assert(
		p2 > 0,
		"resolutionScale for ImageSet must be greater than 0! got " .. tostring(p2)
	)

	return Roact.forwardRef(function(guiObjects, p3)
		local props = {
			[Roact.Ref] = p3,
			[Roact.Children] = guiObjects[Roact.Children],
		}
		local foundGuiObject
		local image
		local flag = false
		local flag2 = false

		for k, guiObject in pairs(guiObjects) do
			if k == "Image" and typeof(guiObject) == "table" then
				if uiblox[guiObject.Image] then
					flag2 = true
					image = guiObject.Image
				else
					flag = true
					foundGuiObject = guiObject
				end
			else
				props[k] = guiObject
			end
		end
		local tokens = useTokens()
		local textSizeOffset = useTextSizeOffset()
		if flag or flag2 then
			local v = if flag2 then image else ImagesInverse[foundGuiObject]
			if v and uiblox[v] then
				if not tokens.Stroke then
					error(
						`No StyleProvider in tree for migrated icon ImageSetComponent.\n UIBlox Icon: {v}, BuilderIcon: {uiblox[v]}`
					)
				end
				local standard = tokens.Stroke.Standard
				return getBuilderIconElement(
					props,
					p,
					uiblox[v],
					v,
					tokens,
					textSizeOffset,
					standard
				)
			end
		end

		if flag then
			for k, v in pairs(foundGuiObject) do
				if not props[k] then
					props[k] = v
				elseif k == "ImageRectOffset" then
					props[k] = v + props[k] * p2
				elseif k == "ImageRectSize" then
					props[k] *= p2
				end
			end
		end

		if flag then
			props = scaleSliceToResolution(props, p2)
		end

		return Roact.createElement(p, props)
	end)
end
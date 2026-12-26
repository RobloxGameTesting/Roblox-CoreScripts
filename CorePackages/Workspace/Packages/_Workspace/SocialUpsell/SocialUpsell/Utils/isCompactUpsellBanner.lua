local SocialUpsell = script:FindFirstAncestor("SocialUpsell")

local Types = require(SocialUpsell.Types)

return function(data): boolean
	return (not data.buttons or #data.buttons < 2)
		and (not data.labelItems or #data.labelItems == 0)
		and not data.image
		and not data.body
		and not data.isDismissable
end
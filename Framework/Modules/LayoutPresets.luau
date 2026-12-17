-- A preset resolves into ordinary layout, header, typography, spacing and
-- theme fields. Profiles store the resolved values so custom edits survive.
local recipes,names={},{}
-- Primary navigation, secondary placement and divider hierarchy are
-- independent. Specify each separator so switching recipes never leaks state.
local holders={Classic=1,Fluent=14,Studio=6,Inspector=12,Ribbon=17,Material=4,Reader=20,Cupertino=2,
	Dashboard=21,Workspace=6,Minimal=15,Toolbar=17,Palette=13,Shelf=22,Navigator=19,Onyx=12,Cobalt=21,Jade=14,Slate=20,Dusk=16}
local inRail={Fluent=true,Ribbon=true,Dashboard=true,Workspace=true,Toolbar=true,Navigator=true,Onyx=true,Cobalt=true,Jade=true,Slate=true,Dusk=true}
local separated={Classic=true,Studio=true,Workspace=true,Shelf=true,Onyx=true,Cobalt=true,Slate=true}
local ruled={Classic=true,Studio=true,Inspector=true,Cupertino=true,Shelf=true,Onyx=true,Cobalt=true,Slate=true}
local function add(name,layout,style,labels,placement,caption,radius,pad,gap,row,corner,colors)
	table.insert(names,name)
	local spacing={}
	if pad then
		spacing={PagePadding=pad,SectionGap=gap,SectionPadding=math.clamp(pad,10,16),
			RowHeight=row,RowPadding=row<38 and 4 or 6,ComponentSpacing=row>40 and 2 or 0}
	end
	if name=="Onyx" then spacing.SectionPadding,spacing.RowPadding=14,4 end
	if name=="Cobalt" then spacing.SectionPadding,spacing.RowPadding=12,3 end
	if name=="Jade" then spacing.RowPadding=5 end
	if name=="Dusk" then spacing.SectionPadding=14 end
	local color={}
	if colors then
		-- Window, rail, secondary navigation, page, card, field, accent, selection, hairline.
		local keys={"Window","Rail","Sidebar","Page","Section","Control","PrimaryColor","TabOnColor","Line"}
		for i,hex in ipairs(colors) do color[keys[i]]=Color3.fromHex(hex) end
		-- Match field text and handles to the actual surface luminance.
		local light=color.Section.G>.55
		color.Handle=Color3.fromHex("FFFFFF")
		color.PrimaryTextColor=Color3.fromHex(light and "171B24" or "F7F8FD")
		color.SecondaryTextColor=color.Section:Lerp(color.PrimaryTextColor,.83)
		color.Muted=color.Section:Lerp(color.PrimaryTextColor,light and .68 or .61)
		color.Inactive=color.Section:Lerp(color.PrimaryTextColor,light and .21 or .27)
		color.Divider=color.Line
		color.Selected=color.TabOnColor
		color.WindowTransparency,color.SectionTransparency,color.ControlTransparency=0,0,0
		color.RailTransparency,color.SidebarTransparency,color.PageTransparency=0,0,0
		color.ShadowTransparency=color.Window.G>.55 and .86 or .64
	end
	recipes[name]=table.freeze({
		layout=layout,style=style,spacing=table.freeze(spacing),corners=corner,colors=table.freeze(color),
		header=table.freeze({
			sidebarHeight="Auto",sidebarWidth=0,
			titlePlacement=inRail[name] and "Tab holder" or "Top bar",
			headerLine=separated[name] or name=="Ribbon",railLine=separated[name]==true,
			sidebarLine=separated[name] or name=="Dashboard",rowLines=ruled[name]==true,
			showBadge=name~="Classic" and name~="Slate",showCategories=name~="Jade",showIndent=true,selectionFade=name~="Cobalt" and name~="Slate",
			showFooter=name~="Cobalt",showProfileName=name~="Slate" and name~="Cobalt",
			markAlign=({Classic="Left",Fluent="Left",Cobalt="Left",Navigator="Left",Slate="Right"})[name] or "Center",
			tabAlign=({Fluent="Left",Navigator="Left",Palette="Center",Minimal="Left",Reader="Center",Toolbar="Left",Cobalt="Left",Jade="Left",Slate="Right",Dusk="Center"})[name] or "Auto",
			subtabType=holders[name],subtabs=placement,format=caption,separator=name=="Classic" and "/" or "›",pageAlign="Left",
			tabDisplay=labels,alignSubtabs=true,tabWidthPercent=100,tabTop=6,tabBottom=gap or 12,tabRadius=radius,
			tabHeight=(name=="Material" or name=="Cupertino") and 44 or 40,tabPaddingX=5,tabPaddingY=5,tabGap=name=="Classic" and 6 or 8,
		}),
	})
end

add("Classic","Sidebar","Classic","Icons","Dock","Breadcrumb",10)
add("Fluent","Frost","Daylight","Icons and text","Page","Tab only",5,16,16,42,"Soft",
	{"FAFBFD","EFF3F8","F9FBFF","F1F4F8","FFFFFF","F2F5F9","125FC2","DCEBFF","DCE3EC"})
add("Studio","Console","Console","Icons","Dock","Breadcrumb",4,11,12,36,"Soft",
	{"202125","191A1D","202125","151619","222327","303136","90BFFF","2B405E","35363B"})
add("Inspector","Inspector","Graphite","Icons","Page header","Page only",5,12,14,36,"Soft",
	{"181A1E","121418","1D2026","101216","1C1F25","282C34","B6A3FF","393450","30343F"})
add("Ribbon","Ribbon","Marine","Icons and text","Dock","Page only",6,16,14,40,"Soft",
	{"172135","1C2942","202D45","10192A","19263A","25344D","70CFFF","274867","2A3954"})
add("Material","Workbench","Pill","Icons and text","Page","Hidden",18,18,18,46,"Round",
	{"F7F5FB","EEEBF6","F4F1FA","F4F1FA","FFFEFF","F0EDF8","6347AC","E5DCF9","E4DFED"})
add("Reader","Reader","Linen","Text","Page","Hidden",6,24,20,48,"Soft",
	{"FAF9F6","FCFBF9","F8F6F1","F4F1EB","FFFEFB","F1EEE8","775037","ECE1D4","E4DFD6"})
add("Cupertino","Dashboard","Porcelain","Icons and text","Page","Tab only",11,18,16,44,"Default",
	{"FAFAFC","FDFDFE","E7E8ED","F2F2F7","FFFFFF","EFF0F5","0063D6","D9E9FF","DFE1E7"})
add("Dashboard","Crossbar","Cloud","Icons and text","Dock","Tab only",7,17,16,42,"Soft",
	{"FFFFFF","FFFFFF","F5F7FA","F0F4F8","FFFFFF","EFF3F7","125CAC","DEECFF","DDE4EC"})
add("Workspace","Bookends","Graphite","Icons","Dock","Page only",6,13,14,38,"Soft",
	{"201E20","191719","211F21","141315","242124","343033","FFB882","523829","3B3539"})
add("Minimal","Minimal","Carbon ink","Text","Page header","Hidden",4,20,18,44,"Soft",
	{"161719","161719","1C1D20","141517","1D1F22","2A2D31","BDD1E7","303A48","2A2E33"})
add("Toolbar","Horizontal","Cloud","Icons and text","Page header","Hidden",6,16,14,40,"Soft",
	{"FEFEFF","FAFBFC","E8ECF4","F5F7FA","FFFFFF","EDF1F6","394CBD","E0E7FC","DBE1EB"})
add("Palette","Floating","Violet ink","Icons","Page","Hidden",14,18,16,42,"Default",
	{"211C2F","312944","2F2741","191522","282237","39314B","CAA6FF","483765","413651"})
add("Shelf","Shelf","Carbon ink","Icons and text","Dock","Breadcrumb",4,12,12,36,"Soft",
	{"1C2022","222629","202729","121618","1F2527","2C3539","FFCC75","493D28","343E42"})
add("Navigator","Navigator","Daylight","Grouped","Page","Tab only",7,16,14,40,"Soft",
	{"FDFEFF","FFFFFF","F3F6FA","F2F5F9","FFFFFF","ECF1F6","225DA7","E0EDFF","DFE5EF"})

-- Full-height sidebars with independent document, dashboard and inspector layouts.
add("Onyx","Onyx","Onyx","Grouped","Page header","Hidden",7,12,12,40,"Default",
	{"101116","0B0C10","14161D","101116","17191F","22252F","709AFF","252B3A","292C36"})
add("Cobalt","Cobalt","Cobalt","Grouped","Page header","Hidden",5,12,12,36,"Soft",
	{"111927","0D1420","141F30","0B111D","141F30","1E2D44","72B3FF","20385A","26364E"})
add("Jade","Jade","Jade","Grouped","Page header","Hidden",9,18,16,44,"Default",
	{"12201F","0D1918","162625","0D1717","172726","213634","64D8BA","20473D","29413F"})
add("Slate","Slate","Slate","Grouped","Page header","Hidden",5,22,18,42,"Soft",
	{"191B1E","16181B","1D2024","141619","1D2025","2A2F36","B8CBE9","313B4D","32373E"})
add("Dusk","Dusk","Dusk","Grouped","Page header","Hidden",12,16,16,44,"Default",
	{"1B1923","15141C","211F2C","121119","211F2B","302C40","C29FFF","403359","353043"})

-- Preserve existing application calls. The gallery only lists the new names.
recipes.Compact=recipes.Fluent
recipes.Split=recipes.Studio
return table.freeze({names=table.freeze(names),recipes=table.freeze(recipes)})

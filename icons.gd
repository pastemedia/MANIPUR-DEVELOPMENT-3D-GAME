extends RefCounted
const PATHS={
 "Build":"M3 21L14 10M9 6L13 2L22 11L18 15ZM4 20L7 17",
 "Districts":"M2 5L9 2L15 5L22 2V19L15 22L9 19L2 22ZM9 2V19M15 5V22",
 "Cabinet":"M2 9L12 3L22 9ZM5 12V18M12 12V18M19 12V18M2 21H22",
 "Reports":"M3 3V21H22M8 15V11M13 15V5M18 15V8",
 "menu":"M3 5H21M3 12H21M3 19H21",
 "close":"M5 5L19 19M5 19L19 5",
 "plus":"M3 12H21M12 3V21","minus":"M3 12H21",
 "north":"M12 2L20 21L12 16L4 21Z",
 "rotate":"M4 11A8 8 0 1 1 6 18M3 4V12H11",
 "coin":"M22 12A10 10 0 1 1 2 12A10 10 0 1 1 22 12M9 7H15M9 10H15M11 7Q16 11 9 13L14 17",
 "people":"M14 7A4 4 0 1 1 6 7A4 4 0 1 1 14 7M2 21V19Q2 14 10 14T18 19V21M18 4Q23 8 18 11M20 15L22 18V21",
 "heart":"M12 21L3 12C-2 4 8 0 12 7C16 0 26 4 21 12Z",
 "Roads":"M8 3L3 21M16 3L21 21M12 4V8M12 14V19",
 "Education":"M2 9L12 4L22 9L12 14ZM6 12V17Q12 21 18 17V12M22 10V16",
 "Health":"M9 3H15V9H21V15H15V21H9V15H3V9H9Z",
 "Nature":"M4 20L15 9M6 17Q0 6 20 3Q20 22 9 18",
 "Housing":"M2 11L12 3L22 11M5 10V21H19V10M10 21V14H14V21",
 "Trade":"M3 10L6 3H18L21 10ZM5 10V21H19V10M9 21V15H15V21",
 "Tourism":"M2 20L10 6L15 14L18 10L23 20ZM7 11L10 13L13 11",
 "Farming":"M12 22V6M12 19Q4 18 3 11Q10 11 12 19M12 14Q20 13 21 5Q13 5 12 14",
 "Safety":"M12 2L21 6Q21 18 12 22Q3 18 3 6ZM8 12L11 15L16 9",
 "check":"M3 12L9 18L21 5","pause":"M8 5V19M16 5V19","play":"M6 4L19 12L6 20Z",
 "pin":"M12 22Q4 14 4 9A8 8 0 0 1 20 9Q20 14 12 22ZM15 9A3 3 0 1 1 9 9A3 3 0 1 1 15 9",
 "flag":"M5 22V3Q10 0 14 3T22 3V13Q18 16 14 13T5 13"
}
static var cache={}
static func get_icon(key):
 if cache.has(key):return cache[key]
 var img=Image.new()
 img.load_svg_from_string('<svg xmlns="http://www.w3.org/2000/svg" width="72" height="72" viewBox="0 0 24 24"><path d="'+PATHS[key]+'" stroke="white" stroke-width="2" fill="none" stroke-linejoin="round" stroke-linecap="round"/></svg>')
 cache[key]=ImageTexture.create_from_image(img)
 return cache[key]

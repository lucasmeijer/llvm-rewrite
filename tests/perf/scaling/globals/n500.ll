; @perf-size: 500
; @opt: -passes=globalopt
; @opt: -O2
; @perf: opt
; @perf: opt -passes=globalopt
; @perf: opt -O2
; @perf: llc -O0 -mtriple=x86_64-unknown-linux-gnu
; @perf: llc -O2 -mtriple=x86_64-unknown-linux-gnu
; @generated: harness/run gen-perf, shape 'globals', n=500
@g0 = internal global i32 0, align 4
@g1 = internal global i32 1, align 4
@g2 = internal global i32 2, align 4
@g3 = internal global i32 3, align 4
@g4 = internal global i32 4, align 4
@g5 = internal global i32 5, align 4
@g6 = internal global i32 6, align 4
@g7 = internal global i32 7, align 4
@g8 = internal global i32 8, align 4
@g9 = internal global i32 9, align 4
@g10 = internal global i32 10, align 4
@g11 = internal global i32 11, align 4
@g12 = internal global i32 12, align 4
@g13 = internal global i32 13, align 4
@g14 = internal global i32 14, align 4
@g15 = internal global i32 15, align 4
@g16 = internal global i32 16, align 4
@g17 = internal global i32 17, align 4
@g18 = internal global i32 18, align 4
@g19 = internal global i32 19, align 4
@g20 = internal global i32 20, align 4
@g21 = internal global i32 21, align 4
@g22 = internal global i32 22, align 4
@g23 = internal global i32 23, align 4
@g24 = internal global i32 24, align 4
@g25 = internal global i32 25, align 4
@g26 = internal global i32 26, align 4
@g27 = internal global i32 27, align 4
@g28 = internal global i32 28, align 4
@g29 = internal global i32 29, align 4
@g30 = internal global i32 30, align 4
@g31 = internal global i32 31, align 4
@g32 = internal global i32 32, align 4
@g33 = internal global i32 33, align 4
@g34 = internal global i32 34, align 4
@g35 = internal global i32 35, align 4
@g36 = internal global i32 36, align 4
@g37 = internal global i32 37, align 4
@g38 = internal global i32 38, align 4
@g39 = internal global i32 39, align 4
@g40 = internal global i32 40, align 4
@g41 = internal global i32 41, align 4
@g42 = internal global i32 42, align 4
@g43 = internal global i32 43, align 4
@g44 = internal global i32 44, align 4
@g45 = internal global i32 45, align 4
@g46 = internal global i32 46, align 4
@g47 = internal global i32 47, align 4
@g48 = internal global i32 48, align 4
@g49 = internal global i32 49, align 4
@g50 = internal global i32 50, align 4
@g51 = internal global i32 51, align 4
@g52 = internal global i32 52, align 4
@g53 = internal global i32 53, align 4
@g54 = internal global i32 54, align 4
@g55 = internal global i32 55, align 4
@g56 = internal global i32 56, align 4
@g57 = internal global i32 57, align 4
@g58 = internal global i32 58, align 4
@g59 = internal global i32 59, align 4
@g60 = internal global i32 60, align 4
@g61 = internal global i32 61, align 4
@g62 = internal global i32 62, align 4
@g63 = internal global i32 63, align 4
@g64 = internal global i32 64, align 4
@g65 = internal global i32 65, align 4
@g66 = internal global i32 66, align 4
@g67 = internal global i32 67, align 4
@g68 = internal global i32 68, align 4
@g69 = internal global i32 69, align 4
@g70 = internal global i32 70, align 4
@g71 = internal global i32 71, align 4
@g72 = internal global i32 72, align 4
@g73 = internal global i32 73, align 4
@g74 = internal global i32 74, align 4
@g75 = internal global i32 75, align 4
@g76 = internal global i32 76, align 4
@g77 = internal global i32 77, align 4
@g78 = internal global i32 78, align 4
@g79 = internal global i32 79, align 4
@g80 = internal global i32 80, align 4
@g81 = internal global i32 81, align 4
@g82 = internal global i32 82, align 4
@g83 = internal global i32 83, align 4
@g84 = internal global i32 84, align 4
@g85 = internal global i32 85, align 4
@g86 = internal global i32 86, align 4
@g87 = internal global i32 87, align 4
@g88 = internal global i32 88, align 4
@g89 = internal global i32 89, align 4
@g90 = internal global i32 90, align 4
@g91 = internal global i32 91, align 4
@g92 = internal global i32 92, align 4
@g93 = internal global i32 93, align 4
@g94 = internal global i32 94, align 4
@g95 = internal global i32 95, align 4
@g96 = internal global i32 96, align 4
@g97 = internal global i32 97, align 4
@g98 = internal global i32 98, align 4
@g99 = internal global i32 99, align 4
@g100 = internal global i32 100, align 4
@g101 = internal global i32 101, align 4
@g102 = internal global i32 102, align 4
@g103 = internal global i32 103, align 4
@g104 = internal global i32 104, align 4
@g105 = internal global i32 105, align 4
@g106 = internal global i32 106, align 4
@g107 = internal global i32 107, align 4
@g108 = internal global i32 108, align 4
@g109 = internal global i32 109, align 4
@g110 = internal global i32 110, align 4
@g111 = internal global i32 111, align 4
@g112 = internal global i32 112, align 4
@g113 = internal global i32 113, align 4
@g114 = internal global i32 114, align 4
@g115 = internal global i32 115, align 4
@g116 = internal global i32 116, align 4
@g117 = internal global i32 117, align 4
@g118 = internal global i32 118, align 4
@g119 = internal global i32 119, align 4
@g120 = internal global i32 120, align 4
@g121 = internal global i32 121, align 4
@g122 = internal global i32 122, align 4
@g123 = internal global i32 123, align 4
@g124 = internal global i32 124, align 4
@g125 = internal global i32 125, align 4
@g126 = internal global i32 126, align 4
@g127 = internal global i32 127, align 4
@g128 = internal global i32 128, align 4
@g129 = internal global i32 129, align 4
@g130 = internal global i32 130, align 4
@g131 = internal global i32 131, align 4
@g132 = internal global i32 132, align 4
@g133 = internal global i32 133, align 4
@g134 = internal global i32 134, align 4
@g135 = internal global i32 135, align 4
@g136 = internal global i32 136, align 4
@g137 = internal global i32 137, align 4
@g138 = internal global i32 138, align 4
@g139 = internal global i32 139, align 4
@g140 = internal global i32 140, align 4
@g141 = internal global i32 141, align 4
@g142 = internal global i32 142, align 4
@g143 = internal global i32 143, align 4
@g144 = internal global i32 144, align 4
@g145 = internal global i32 145, align 4
@g146 = internal global i32 146, align 4
@g147 = internal global i32 147, align 4
@g148 = internal global i32 148, align 4
@g149 = internal global i32 149, align 4
@g150 = internal global i32 150, align 4
@g151 = internal global i32 151, align 4
@g152 = internal global i32 152, align 4
@g153 = internal global i32 153, align 4
@g154 = internal global i32 154, align 4
@g155 = internal global i32 155, align 4
@g156 = internal global i32 156, align 4
@g157 = internal global i32 157, align 4
@g158 = internal global i32 158, align 4
@g159 = internal global i32 159, align 4
@g160 = internal global i32 160, align 4
@g161 = internal global i32 161, align 4
@g162 = internal global i32 162, align 4
@g163 = internal global i32 163, align 4
@g164 = internal global i32 164, align 4
@g165 = internal global i32 165, align 4
@g166 = internal global i32 166, align 4
@g167 = internal global i32 167, align 4
@g168 = internal global i32 168, align 4
@g169 = internal global i32 169, align 4
@g170 = internal global i32 170, align 4
@g171 = internal global i32 171, align 4
@g172 = internal global i32 172, align 4
@g173 = internal global i32 173, align 4
@g174 = internal global i32 174, align 4
@g175 = internal global i32 175, align 4
@g176 = internal global i32 176, align 4
@g177 = internal global i32 177, align 4
@g178 = internal global i32 178, align 4
@g179 = internal global i32 179, align 4
@g180 = internal global i32 180, align 4
@g181 = internal global i32 181, align 4
@g182 = internal global i32 182, align 4
@g183 = internal global i32 183, align 4
@g184 = internal global i32 184, align 4
@g185 = internal global i32 185, align 4
@g186 = internal global i32 186, align 4
@g187 = internal global i32 187, align 4
@g188 = internal global i32 188, align 4
@g189 = internal global i32 189, align 4
@g190 = internal global i32 190, align 4
@g191 = internal global i32 191, align 4
@g192 = internal global i32 192, align 4
@g193 = internal global i32 193, align 4
@g194 = internal global i32 194, align 4
@g195 = internal global i32 195, align 4
@g196 = internal global i32 196, align 4
@g197 = internal global i32 197, align 4
@g198 = internal global i32 198, align 4
@g199 = internal global i32 199, align 4
@g200 = internal global i32 200, align 4
@g201 = internal global i32 201, align 4
@g202 = internal global i32 202, align 4
@g203 = internal global i32 203, align 4
@g204 = internal global i32 204, align 4
@g205 = internal global i32 205, align 4
@g206 = internal global i32 206, align 4
@g207 = internal global i32 207, align 4
@g208 = internal global i32 208, align 4
@g209 = internal global i32 209, align 4
@g210 = internal global i32 210, align 4
@g211 = internal global i32 211, align 4
@g212 = internal global i32 212, align 4
@g213 = internal global i32 213, align 4
@g214 = internal global i32 214, align 4
@g215 = internal global i32 215, align 4
@g216 = internal global i32 216, align 4
@g217 = internal global i32 217, align 4
@g218 = internal global i32 218, align 4
@g219 = internal global i32 219, align 4
@g220 = internal global i32 220, align 4
@g221 = internal global i32 221, align 4
@g222 = internal global i32 222, align 4
@g223 = internal global i32 223, align 4
@g224 = internal global i32 224, align 4
@g225 = internal global i32 225, align 4
@g226 = internal global i32 226, align 4
@g227 = internal global i32 227, align 4
@g228 = internal global i32 228, align 4
@g229 = internal global i32 229, align 4
@g230 = internal global i32 230, align 4
@g231 = internal global i32 231, align 4
@g232 = internal global i32 232, align 4
@g233 = internal global i32 233, align 4
@g234 = internal global i32 234, align 4
@g235 = internal global i32 235, align 4
@g236 = internal global i32 236, align 4
@g237 = internal global i32 237, align 4
@g238 = internal global i32 238, align 4
@g239 = internal global i32 239, align 4
@g240 = internal global i32 240, align 4
@g241 = internal global i32 241, align 4
@g242 = internal global i32 242, align 4
@g243 = internal global i32 243, align 4
@g244 = internal global i32 244, align 4
@g245 = internal global i32 245, align 4
@g246 = internal global i32 246, align 4
@g247 = internal global i32 247, align 4
@g248 = internal global i32 248, align 4
@g249 = internal global i32 249, align 4
@g250 = internal global i32 250, align 4
@g251 = internal global i32 251, align 4
@g252 = internal global i32 252, align 4
@g253 = internal global i32 253, align 4
@g254 = internal global i32 254, align 4
@g255 = internal global i32 255, align 4
@g256 = internal global i32 256, align 4
@g257 = internal global i32 257, align 4
@g258 = internal global i32 258, align 4
@g259 = internal global i32 259, align 4
@g260 = internal global i32 260, align 4
@g261 = internal global i32 261, align 4
@g262 = internal global i32 262, align 4
@g263 = internal global i32 263, align 4
@g264 = internal global i32 264, align 4
@g265 = internal global i32 265, align 4
@g266 = internal global i32 266, align 4
@g267 = internal global i32 267, align 4
@g268 = internal global i32 268, align 4
@g269 = internal global i32 269, align 4
@g270 = internal global i32 270, align 4
@g271 = internal global i32 271, align 4
@g272 = internal global i32 272, align 4
@g273 = internal global i32 273, align 4
@g274 = internal global i32 274, align 4
@g275 = internal global i32 275, align 4
@g276 = internal global i32 276, align 4
@g277 = internal global i32 277, align 4
@g278 = internal global i32 278, align 4
@g279 = internal global i32 279, align 4
@g280 = internal global i32 280, align 4
@g281 = internal global i32 281, align 4
@g282 = internal global i32 282, align 4
@g283 = internal global i32 283, align 4
@g284 = internal global i32 284, align 4
@g285 = internal global i32 285, align 4
@g286 = internal global i32 286, align 4
@g287 = internal global i32 287, align 4
@g288 = internal global i32 288, align 4
@g289 = internal global i32 289, align 4
@g290 = internal global i32 290, align 4
@g291 = internal global i32 291, align 4
@g292 = internal global i32 292, align 4
@g293 = internal global i32 293, align 4
@g294 = internal global i32 294, align 4
@g295 = internal global i32 295, align 4
@g296 = internal global i32 296, align 4
@g297 = internal global i32 297, align 4
@g298 = internal global i32 298, align 4
@g299 = internal global i32 299, align 4
@g300 = internal global i32 300, align 4
@g301 = internal global i32 301, align 4
@g302 = internal global i32 302, align 4
@g303 = internal global i32 303, align 4
@g304 = internal global i32 304, align 4
@g305 = internal global i32 305, align 4
@g306 = internal global i32 306, align 4
@g307 = internal global i32 307, align 4
@g308 = internal global i32 308, align 4
@g309 = internal global i32 309, align 4
@g310 = internal global i32 310, align 4
@g311 = internal global i32 311, align 4
@g312 = internal global i32 312, align 4
@g313 = internal global i32 313, align 4
@g314 = internal global i32 314, align 4
@g315 = internal global i32 315, align 4
@g316 = internal global i32 316, align 4
@g317 = internal global i32 317, align 4
@g318 = internal global i32 318, align 4
@g319 = internal global i32 319, align 4
@g320 = internal global i32 320, align 4
@g321 = internal global i32 321, align 4
@g322 = internal global i32 322, align 4
@g323 = internal global i32 323, align 4
@g324 = internal global i32 324, align 4
@g325 = internal global i32 325, align 4
@g326 = internal global i32 326, align 4
@g327 = internal global i32 327, align 4
@g328 = internal global i32 328, align 4
@g329 = internal global i32 329, align 4
@g330 = internal global i32 330, align 4
@g331 = internal global i32 331, align 4
@g332 = internal global i32 332, align 4
@g333 = internal global i32 333, align 4
@g334 = internal global i32 334, align 4
@g335 = internal global i32 335, align 4
@g336 = internal global i32 336, align 4
@g337 = internal global i32 337, align 4
@g338 = internal global i32 338, align 4
@g339 = internal global i32 339, align 4
@g340 = internal global i32 340, align 4
@g341 = internal global i32 341, align 4
@g342 = internal global i32 342, align 4
@g343 = internal global i32 343, align 4
@g344 = internal global i32 344, align 4
@g345 = internal global i32 345, align 4
@g346 = internal global i32 346, align 4
@g347 = internal global i32 347, align 4
@g348 = internal global i32 348, align 4
@g349 = internal global i32 349, align 4
@g350 = internal global i32 350, align 4
@g351 = internal global i32 351, align 4
@g352 = internal global i32 352, align 4
@g353 = internal global i32 353, align 4
@g354 = internal global i32 354, align 4
@g355 = internal global i32 355, align 4
@g356 = internal global i32 356, align 4
@g357 = internal global i32 357, align 4
@g358 = internal global i32 358, align 4
@g359 = internal global i32 359, align 4
@g360 = internal global i32 360, align 4
@g361 = internal global i32 361, align 4
@g362 = internal global i32 362, align 4
@g363 = internal global i32 363, align 4
@g364 = internal global i32 364, align 4
@g365 = internal global i32 365, align 4
@g366 = internal global i32 366, align 4
@g367 = internal global i32 367, align 4
@g368 = internal global i32 368, align 4
@g369 = internal global i32 369, align 4
@g370 = internal global i32 370, align 4
@g371 = internal global i32 371, align 4
@g372 = internal global i32 372, align 4
@g373 = internal global i32 373, align 4
@g374 = internal global i32 374, align 4
@g375 = internal global i32 375, align 4
@g376 = internal global i32 376, align 4
@g377 = internal global i32 377, align 4
@g378 = internal global i32 378, align 4
@g379 = internal global i32 379, align 4
@g380 = internal global i32 380, align 4
@g381 = internal global i32 381, align 4
@g382 = internal global i32 382, align 4
@g383 = internal global i32 383, align 4
@g384 = internal global i32 384, align 4
@g385 = internal global i32 385, align 4
@g386 = internal global i32 386, align 4
@g387 = internal global i32 387, align 4
@g388 = internal global i32 388, align 4
@g389 = internal global i32 389, align 4
@g390 = internal global i32 390, align 4
@g391 = internal global i32 391, align 4
@g392 = internal global i32 392, align 4
@g393 = internal global i32 393, align 4
@g394 = internal global i32 394, align 4
@g395 = internal global i32 395, align 4
@g396 = internal global i32 396, align 4
@g397 = internal global i32 397, align 4
@g398 = internal global i32 398, align 4
@g399 = internal global i32 399, align 4
@g400 = internal global i32 400, align 4
@g401 = internal global i32 401, align 4
@g402 = internal global i32 402, align 4
@g403 = internal global i32 403, align 4
@g404 = internal global i32 404, align 4
@g405 = internal global i32 405, align 4
@g406 = internal global i32 406, align 4
@g407 = internal global i32 407, align 4
@g408 = internal global i32 408, align 4
@g409 = internal global i32 409, align 4
@g410 = internal global i32 410, align 4
@g411 = internal global i32 411, align 4
@g412 = internal global i32 412, align 4
@g413 = internal global i32 413, align 4
@g414 = internal global i32 414, align 4
@g415 = internal global i32 415, align 4
@g416 = internal global i32 416, align 4
@g417 = internal global i32 417, align 4
@g418 = internal global i32 418, align 4
@g419 = internal global i32 419, align 4
@g420 = internal global i32 420, align 4
@g421 = internal global i32 421, align 4
@g422 = internal global i32 422, align 4
@g423 = internal global i32 423, align 4
@g424 = internal global i32 424, align 4
@g425 = internal global i32 425, align 4
@g426 = internal global i32 426, align 4
@g427 = internal global i32 427, align 4
@g428 = internal global i32 428, align 4
@g429 = internal global i32 429, align 4
@g430 = internal global i32 430, align 4
@g431 = internal global i32 431, align 4
@g432 = internal global i32 432, align 4
@g433 = internal global i32 433, align 4
@g434 = internal global i32 434, align 4
@g435 = internal global i32 435, align 4
@g436 = internal global i32 436, align 4
@g437 = internal global i32 437, align 4
@g438 = internal global i32 438, align 4
@g439 = internal global i32 439, align 4
@g440 = internal global i32 440, align 4
@g441 = internal global i32 441, align 4
@g442 = internal global i32 442, align 4
@g443 = internal global i32 443, align 4
@g444 = internal global i32 444, align 4
@g445 = internal global i32 445, align 4
@g446 = internal global i32 446, align 4
@g447 = internal global i32 447, align 4
@g448 = internal global i32 448, align 4
@g449 = internal global i32 449, align 4
@g450 = internal global i32 450, align 4
@g451 = internal global i32 451, align 4
@g452 = internal global i32 452, align 4
@g453 = internal global i32 453, align 4
@g454 = internal global i32 454, align 4
@g455 = internal global i32 455, align 4
@g456 = internal global i32 456, align 4
@g457 = internal global i32 457, align 4
@g458 = internal global i32 458, align 4
@g459 = internal global i32 459, align 4
@g460 = internal global i32 460, align 4
@g461 = internal global i32 461, align 4
@g462 = internal global i32 462, align 4
@g463 = internal global i32 463, align 4
@g464 = internal global i32 464, align 4
@g465 = internal global i32 465, align 4
@g466 = internal global i32 466, align 4
@g467 = internal global i32 467, align 4
@g468 = internal global i32 468, align 4
@g469 = internal global i32 469, align 4
@g470 = internal global i32 470, align 4
@g471 = internal global i32 471, align 4
@g472 = internal global i32 472, align 4
@g473 = internal global i32 473, align 4
@g474 = internal global i32 474, align 4
@g475 = internal global i32 475, align 4
@g476 = internal global i32 476, align 4
@g477 = internal global i32 477, align 4
@g478 = internal global i32 478, align 4
@g479 = internal global i32 479, align 4
@g480 = internal global i32 480, align 4
@g481 = internal global i32 481, align 4
@g482 = internal global i32 482, align 4
@g483 = internal global i32 483, align 4
@g484 = internal global i32 484, align 4
@g485 = internal global i32 485, align 4
@g486 = internal global i32 486, align 4
@g487 = internal global i32 487, align 4
@g488 = internal global i32 488, align 4
@g489 = internal global i32 489, align 4
@g490 = internal global i32 490, align 4
@g491 = internal global i32 491, align 4
@g492 = internal global i32 492, align 4
@g493 = internal global i32 493, align 4
@g494 = internal global i32 494, align 4
@g495 = internal global i32 495, align 4
@g496 = internal global i32 496, align 4
@g497 = internal global i32 497, align 4
@g498 = internal global i32 498, align 4
@g499 = internal global i32 499, align 4
define void @set0(i32 %v) {
  store i32 %v, ptr @g0, align 4
  ret void
}
define i32 @get0() {
  %v = load i32, ptr @g0, align 4
  ret i32 %v
}
define void @set1(i32 %v) {
  store i32 %v, ptr @g1, align 4
  ret void
}
define i32 @get1() {
  %v = load i32, ptr @g1, align 4
  ret i32 %v
}
define void @set2(i32 %v) {
  store i32 %v, ptr @g2, align 4
  ret void
}
define i32 @get2() {
  %v = load i32, ptr @g2, align 4
  ret i32 %v
}
define void @set3(i32 %v) {
  store i32 %v, ptr @g3, align 4
  ret void
}
define i32 @get3() {
  %v = load i32, ptr @g3, align 4
  ret i32 %v
}
define void @set4(i32 %v) {
  store i32 %v, ptr @g4, align 4
  ret void
}
define i32 @get4() {
  %v = load i32, ptr @g4, align 4
  ret i32 %v
}
define void @set5(i32 %v) {
  store i32 %v, ptr @g5, align 4
  ret void
}
define i32 @get5() {
  %v = load i32, ptr @g5, align 4
  ret i32 %v
}
define void @set6(i32 %v) {
  store i32 %v, ptr @g6, align 4
  ret void
}
define i32 @get6() {
  %v = load i32, ptr @g6, align 4
  ret i32 %v
}
define void @set7(i32 %v) {
  store i32 %v, ptr @g7, align 4
  ret void
}
define i32 @get7() {
  %v = load i32, ptr @g7, align 4
  ret i32 %v
}
define void @set8(i32 %v) {
  store i32 %v, ptr @g8, align 4
  ret void
}
define i32 @get8() {
  %v = load i32, ptr @g8, align 4
  ret i32 %v
}
define void @set9(i32 %v) {
  store i32 %v, ptr @g9, align 4
  ret void
}
define i32 @get9() {
  %v = load i32, ptr @g9, align 4
  ret i32 %v
}
define void @set10(i32 %v) {
  store i32 %v, ptr @g10, align 4
  ret void
}
define i32 @get10() {
  %v = load i32, ptr @g10, align 4
  ret i32 %v
}
define void @set11(i32 %v) {
  store i32 %v, ptr @g11, align 4
  ret void
}
define i32 @get11() {
  %v = load i32, ptr @g11, align 4
  ret i32 %v
}
define void @set12(i32 %v) {
  store i32 %v, ptr @g12, align 4
  ret void
}
define i32 @get12() {
  %v = load i32, ptr @g12, align 4
  ret i32 %v
}
define void @set13(i32 %v) {
  store i32 %v, ptr @g13, align 4
  ret void
}
define i32 @get13() {
  %v = load i32, ptr @g13, align 4
  ret i32 %v
}
define void @set14(i32 %v) {
  store i32 %v, ptr @g14, align 4
  ret void
}
define i32 @get14() {
  %v = load i32, ptr @g14, align 4
  ret i32 %v
}
define void @set15(i32 %v) {
  store i32 %v, ptr @g15, align 4
  ret void
}
define i32 @get15() {
  %v = load i32, ptr @g15, align 4
  ret i32 %v
}
define void @set16(i32 %v) {
  store i32 %v, ptr @g16, align 4
  ret void
}
define i32 @get16() {
  %v = load i32, ptr @g16, align 4
  ret i32 %v
}
define void @set17(i32 %v) {
  store i32 %v, ptr @g17, align 4
  ret void
}
define i32 @get17() {
  %v = load i32, ptr @g17, align 4
  ret i32 %v
}
define void @set18(i32 %v) {
  store i32 %v, ptr @g18, align 4
  ret void
}
define i32 @get18() {
  %v = load i32, ptr @g18, align 4
  ret i32 %v
}
define void @set19(i32 %v) {
  store i32 %v, ptr @g19, align 4
  ret void
}
define i32 @get19() {
  %v = load i32, ptr @g19, align 4
  ret i32 %v
}
define void @set20(i32 %v) {
  store i32 %v, ptr @g20, align 4
  ret void
}
define i32 @get20() {
  %v = load i32, ptr @g20, align 4
  ret i32 %v
}
define void @set21(i32 %v) {
  store i32 %v, ptr @g21, align 4
  ret void
}
define i32 @get21() {
  %v = load i32, ptr @g21, align 4
  ret i32 %v
}
define void @set22(i32 %v) {
  store i32 %v, ptr @g22, align 4
  ret void
}
define i32 @get22() {
  %v = load i32, ptr @g22, align 4
  ret i32 %v
}
define void @set23(i32 %v) {
  store i32 %v, ptr @g23, align 4
  ret void
}
define i32 @get23() {
  %v = load i32, ptr @g23, align 4
  ret i32 %v
}
define void @set24(i32 %v) {
  store i32 %v, ptr @g24, align 4
  ret void
}
define i32 @get24() {
  %v = load i32, ptr @g24, align 4
  ret i32 %v
}
define void @set25(i32 %v) {
  store i32 %v, ptr @g25, align 4
  ret void
}
define i32 @get25() {
  %v = load i32, ptr @g25, align 4
  ret i32 %v
}
define void @set26(i32 %v) {
  store i32 %v, ptr @g26, align 4
  ret void
}
define i32 @get26() {
  %v = load i32, ptr @g26, align 4
  ret i32 %v
}
define void @set27(i32 %v) {
  store i32 %v, ptr @g27, align 4
  ret void
}
define i32 @get27() {
  %v = load i32, ptr @g27, align 4
  ret i32 %v
}
define void @set28(i32 %v) {
  store i32 %v, ptr @g28, align 4
  ret void
}
define i32 @get28() {
  %v = load i32, ptr @g28, align 4
  ret i32 %v
}
define void @set29(i32 %v) {
  store i32 %v, ptr @g29, align 4
  ret void
}
define i32 @get29() {
  %v = load i32, ptr @g29, align 4
  ret i32 %v
}
define void @set30(i32 %v) {
  store i32 %v, ptr @g30, align 4
  ret void
}
define i32 @get30() {
  %v = load i32, ptr @g30, align 4
  ret i32 %v
}
define void @set31(i32 %v) {
  store i32 %v, ptr @g31, align 4
  ret void
}
define i32 @get31() {
  %v = load i32, ptr @g31, align 4
  ret i32 %v
}
define void @set32(i32 %v) {
  store i32 %v, ptr @g32, align 4
  ret void
}
define i32 @get32() {
  %v = load i32, ptr @g32, align 4
  ret i32 %v
}
define void @set33(i32 %v) {
  store i32 %v, ptr @g33, align 4
  ret void
}
define i32 @get33() {
  %v = load i32, ptr @g33, align 4
  ret i32 %v
}
define void @set34(i32 %v) {
  store i32 %v, ptr @g34, align 4
  ret void
}
define i32 @get34() {
  %v = load i32, ptr @g34, align 4
  ret i32 %v
}
define void @set35(i32 %v) {
  store i32 %v, ptr @g35, align 4
  ret void
}
define i32 @get35() {
  %v = load i32, ptr @g35, align 4
  ret i32 %v
}
define void @set36(i32 %v) {
  store i32 %v, ptr @g36, align 4
  ret void
}
define i32 @get36() {
  %v = load i32, ptr @g36, align 4
  ret i32 %v
}
define void @set37(i32 %v) {
  store i32 %v, ptr @g37, align 4
  ret void
}
define i32 @get37() {
  %v = load i32, ptr @g37, align 4
  ret i32 %v
}
define void @set38(i32 %v) {
  store i32 %v, ptr @g38, align 4
  ret void
}
define i32 @get38() {
  %v = load i32, ptr @g38, align 4
  ret i32 %v
}
define void @set39(i32 %v) {
  store i32 %v, ptr @g39, align 4
  ret void
}
define i32 @get39() {
  %v = load i32, ptr @g39, align 4
  ret i32 %v
}
define void @set40(i32 %v) {
  store i32 %v, ptr @g40, align 4
  ret void
}
define i32 @get40() {
  %v = load i32, ptr @g40, align 4
  ret i32 %v
}
define void @set41(i32 %v) {
  store i32 %v, ptr @g41, align 4
  ret void
}
define i32 @get41() {
  %v = load i32, ptr @g41, align 4
  ret i32 %v
}
define void @set42(i32 %v) {
  store i32 %v, ptr @g42, align 4
  ret void
}
define i32 @get42() {
  %v = load i32, ptr @g42, align 4
  ret i32 %v
}
define void @set43(i32 %v) {
  store i32 %v, ptr @g43, align 4
  ret void
}
define i32 @get43() {
  %v = load i32, ptr @g43, align 4
  ret i32 %v
}
define void @set44(i32 %v) {
  store i32 %v, ptr @g44, align 4
  ret void
}
define i32 @get44() {
  %v = load i32, ptr @g44, align 4
  ret i32 %v
}
define void @set45(i32 %v) {
  store i32 %v, ptr @g45, align 4
  ret void
}
define i32 @get45() {
  %v = load i32, ptr @g45, align 4
  ret i32 %v
}
define void @set46(i32 %v) {
  store i32 %v, ptr @g46, align 4
  ret void
}
define i32 @get46() {
  %v = load i32, ptr @g46, align 4
  ret i32 %v
}
define void @set47(i32 %v) {
  store i32 %v, ptr @g47, align 4
  ret void
}
define i32 @get47() {
  %v = load i32, ptr @g47, align 4
  ret i32 %v
}
define void @set48(i32 %v) {
  store i32 %v, ptr @g48, align 4
  ret void
}
define i32 @get48() {
  %v = load i32, ptr @g48, align 4
  ret i32 %v
}
define void @set49(i32 %v) {
  store i32 %v, ptr @g49, align 4
  ret void
}
define i32 @get49() {
  %v = load i32, ptr @g49, align 4
  ret i32 %v
}
define void @set50(i32 %v) {
  store i32 %v, ptr @g50, align 4
  ret void
}
define i32 @get50() {
  %v = load i32, ptr @g50, align 4
  ret i32 %v
}
define void @set51(i32 %v) {
  store i32 %v, ptr @g51, align 4
  ret void
}
define i32 @get51() {
  %v = load i32, ptr @g51, align 4
  ret i32 %v
}
define void @set52(i32 %v) {
  store i32 %v, ptr @g52, align 4
  ret void
}
define i32 @get52() {
  %v = load i32, ptr @g52, align 4
  ret i32 %v
}
define void @set53(i32 %v) {
  store i32 %v, ptr @g53, align 4
  ret void
}
define i32 @get53() {
  %v = load i32, ptr @g53, align 4
  ret i32 %v
}
define void @set54(i32 %v) {
  store i32 %v, ptr @g54, align 4
  ret void
}
define i32 @get54() {
  %v = load i32, ptr @g54, align 4
  ret i32 %v
}
define void @set55(i32 %v) {
  store i32 %v, ptr @g55, align 4
  ret void
}
define i32 @get55() {
  %v = load i32, ptr @g55, align 4
  ret i32 %v
}
define void @set56(i32 %v) {
  store i32 %v, ptr @g56, align 4
  ret void
}
define i32 @get56() {
  %v = load i32, ptr @g56, align 4
  ret i32 %v
}
define void @set57(i32 %v) {
  store i32 %v, ptr @g57, align 4
  ret void
}
define i32 @get57() {
  %v = load i32, ptr @g57, align 4
  ret i32 %v
}
define void @set58(i32 %v) {
  store i32 %v, ptr @g58, align 4
  ret void
}
define i32 @get58() {
  %v = load i32, ptr @g58, align 4
  ret i32 %v
}
define void @set59(i32 %v) {
  store i32 %v, ptr @g59, align 4
  ret void
}
define i32 @get59() {
  %v = load i32, ptr @g59, align 4
  ret i32 %v
}
define void @set60(i32 %v) {
  store i32 %v, ptr @g60, align 4
  ret void
}
define i32 @get60() {
  %v = load i32, ptr @g60, align 4
  ret i32 %v
}
define void @set61(i32 %v) {
  store i32 %v, ptr @g61, align 4
  ret void
}
define i32 @get61() {
  %v = load i32, ptr @g61, align 4
  ret i32 %v
}
define void @set62(i32 %v) {
  store i32 %v, ptr @g62, align 4
  ret void
}
define i32 @get62() {
  %v = load i32, ptr @g62, align 4
  ret i32 %v
}
define void @set63(i32 %v) {
  store i32 %v, ptr @g63, align 4
  ret void
}
define i32 @get63() {
  %v = load i32, ptr @g63, align 4
  ret i32 %v
}
define void @set64(i32 %v) {
  store i32 %v, ptr @g64, align 4
  ret void
}
define i32 @get64() {
  %v = load i32, ptr @g64, align 4
  ret i32 %v
}
define void @set65(i32 %v) {
  store i32 %v, ptr @g65, align 4
  ret void
}
define i32 @get65() {
  %v = load i32, ptr @g65, align 4
  ret i32 %v
}
define void @set66(i32 %v) {
  store i32 %v, ptr @g66, align 4
  ret void
}
define i32 @get66() {
  %v = load i32, ptr @g66, align 4
  ret i32 %v
}
define void @set67(i32 %v) {
  store i32 %v, ptr @g67, align 4
  ret void
}
define i32 @get67() {
  %v = load i32, ptr @g67, align 4
  ret i32 %v
}
define void @set68(i32 %v) {
  store i32 %v, ptr @g68, align 4
  ret void
}
define i32 @get68() {
  %v = load i32, ptr @g68, align 4
  ret i32 %v
}
define void @set69(i32 %v) {
  store i32 %v, ptr @g69, align 4
  ret void
}
define i32 @get69() {
  %v = load i32, ptr @g69, align 4
  ret i32 %v
}
define void @set70(i32 %v) {
  store i32 %v, ptr @g70, align 4
  ret void
}
define i32 @get70() {
  %v = load i32, ptr @g70, align 4
  ret i32 %v
}
define void @set71(i32 %v) {
  store i32 %v, ptr @g71, align 4
  ret void
}
define i32 @get71() {
  %v = load i32, ptr @g71, align 4
  ret i32 %v
}
define void @set72(i32 %v) {
  store i32 %v, ptr @g72, align 4
  ret void
}
define i32 @get72() {
  %v = load i32, ptr @g72, align 4
  ret i32 %v
}
define void @set73(i32 %v) {
  store i32 %v, ptr @g73, align 4
  ret void
}
define i32 @get73() {
  %v = load i32, ptr @g73, align 4
  ret i32 %v
}
define void @set74(i32 %v) {
  store i32 %v, ptr @g74, align 4
  ret void
}
define i32 @get74() {
  %v = load i32, ptr @g74, align 4
  ret i32 %v
}
define void @set75(i32 %v) {
  store i32 %v, ptr @g75, align 4
  ret void
}
define i32 @get75() {
  %v = load i32, ptr @g75, align 4
  ret i32 %v
}
define void @set76(i32 %v) {
  store i32 %v, ptr @g76, align 4
  ret void
}
define i32 @get76() {
  %v = load i32, ptr @g76, align 4
  ret i32 %v
}
define void @set77(i32 %v) {
  store i32 %v, ptr @g77, align 4
  ret void
}
define i32 @get77() {
  %v = load i32, ptr @g77, align 4
  ret i32 %v
}
define void @set78(i32 %v) {
  store i32 %v, ptr @g78, align 4
  ret void
}
define i32 @get78() {
  %v = load i32, ptr @g78, align 4
  ret i32 %v
}
define void @set79(i32 %v) {
  store i32 %v, ptr @g79, align 4
  ret void
}
define i32 @get79() {
  %v = load i32, ptr @g79, align 4
  ret i32 %v
}
define void @set80(i32 %v) {
  store i32 %v, ptr @g80, align 4
  ret void
}
define i32 @get80() {
  %v = load i32, ptr @g80, align 4
  ret i32 %v
}
define void @set81(i32 %v) {
  store i32 %v, ptr @g81, align 4
  ret void
}
define i32 @get81() {
  %v = load i32, ptr @g81, align 4
  ret i32 %v
}
define void @set82(i32 %v) {
  store i32 %v, ptr @g82, align 4
  ret void
}
define i32 @get82() {
  %v = load i32, ptr @g82, align 4
  ret i32 %v
}
define void @set83(i32 %v) {
  store i32 %v, ptr @g83, align 4
  ret void
}
define i32 @get83() {
  %v = load i32, ptr @g83, align 4
  ret i32 %v
}
define void @set84(i32 %v) {
  store i32 %v, ptr @g84, align 4
  ret void
}
define i32 @get84() {
  %v = load i32, ptr @g84, align 4
  ret i32 %v
}
define void @set85(i32 %v) {
  store i32 %v, ptr @g85, align 4
  ret void
}
define i32 @get85() {
  %v = load i32, ptr @g85, align 4
  ret i32 %v
}
define void @set86(i32 %v) {
  store i32 %v, ptr @g86, align 4
  ret void
}
define i32 @get86() {
  %v = load i32, ptr @g86, align 4
  ret i32 %v
}
define void @set87(i32 %v) {
  store i32 %v, ptr @g87, align 4
  ret void
}
define i32 @get87() {
  %v = load i32, ptr @g87, align 4
  ret i32 %v
}
define void @set88(i32 %v) {
  store i32 %v, ptr @g88, align 4
  ret void
}
define i32 @get88() {
  %v = load i32, ptr @g88, align 4
  ret i32 %v
}
define void @set89(i32 %v) {
  store i32 %v, ptr @g89, align 4
  ret void
}
define i32 @get89() {
  %v = load i32, ptr @g89, align 4
  ret i32 %v
}
define void @set90(i32 %v) {
  store i32 %v, ptr @g90, align 4
  ret void
}
define i32 @get90() {
  %v = load i32, ptr @g90, align 4
  ret i32 %v
}
define void @set91(i32 %v) {
  store i32 %v, ptr @g91, align 4
  ret void
}
define i32 @get91() {
  %v = load i32, ptr @g91, align 4
  ret i32 %v
}
define void @set92(i32 %v) {
  store i32 %v, ptr @g92, align 4
  ret void
}
define i32 @get92() {
  %v = load i32, ptr @g92, align 4
  ret i32 %v
}
define void @set93(i32 %v) {
  store i32 %v, ptr @g93, align 4
  ret void
}
define i32 @get93() {
  %v = load i32, ptr @g93, align 4
  ret i32 %v
}
define void @set94(i32 %v) {
  store i32 %v, ptr @g94, align 4
  ret void
}
define i32 @get94() {
  %v = load i32, ptr @g94, align 4
  ret i32 %v
}
define void @set95(i32 %v) {
  store i32 %v, ptr @g95, align 4
  ret void
}
define i32 @get95() {
  %v = load i32, ptr @g95, align 4
  ret i32 %v
}
define void @set96(i32 %v) {
  store i32 %v, ptr @g96, align 4
  ret void
}
define i32 @get96() {
  %v = load i32, ptr @g96, align 4
  ret i32 %v
}
define void @set97(i32 %v) {
  store i32 %v, ptr @g97, align 4
  ret void
}
define i32 @get97() {
  %v = load i32, ptr @g97, align 4
  ret i32 %v
}
define void @set98(i32 %v) {
  store i32 %v, ptr @g98, align 4
  ret void
}
define i32 @get98() {
  %v = load i32, ptr @g98, align 4
  ret i32 %v
}
define void @set99(i32 %v) {
  store i32 %v, ptr @g99, align 4
  ret void
}
define i32 @get99() {
  %v = load i32, ptr @g99, align 4
  ret i32 %v
}
define void @set100(i32 %v) {
  store i32 %v, ptr @g100, align 4
  ret void
}
define i32 @get100() {
  %v = load i32, ptr @g100, align 4
  ret i32 %v
}
define void @set101(i32 %v) {
  store i32 %v, ptr @g101, align 4
  ret void
}
define i32 @get101() {
  %v = load i32, ptr @g101, align 4
  ret i32 %v
}
define void @set102(i32 %v) {
  store i32 %v, ptr @g102, align 4
  ret void
}
define i32 @get102() {
  %v = load i32, ptr @g102, align 4
  ret i32 %v
}
define void @set103(i32 %v) {
  store i32 %v, ptr @g103, align 4
  ret void
}
define i32 @get103() {
  %v = load i32, ptr @g103, align 4
  ret i32 %v
}
define void @set104(i32 %v) {
  store i32 %v, ptr @g104, align 4
  ret void
}
define i32 @get104() {
  %v = load i32, ptr @g104, align 4
  ret i32 %v
}
define void @set105(i32 %v) {
  store i32 %v, ptr @g105, align 4
  ret void
}
define i32 @get105() {
  %v = load i32, ptr @g105, align 4
  ret i32 %v
}
define void @set106(i32 %v) {
  store i32 %v, ptr @g106, align 4
  ret void
}
define i32 @get106() {
  %v = load i32, ptr @g106, align 4
  ret i32 %v
}
define void @set107(i32 %v) {
  store i32 %v, ptr @g107, align 4
  ret void
}
define i32 @get107() {
  %v = load i32, ptr @g107, align 4
  ret i32 %v
}
define void @set108(i32 %v) {
  store i32 %v, ptr @g108, align 4
  ret void
}
define i32 @get108() {
  %v = load i32, ptr @g108, align 4
  ret i32 %v
}
define void @set109(i32 %v) {
  store i32 %v, ptr @g109, align 4
  ret void
}
define i32 @get109() {
  %v = load i32, ptr @g109, align 4
  ret i32 %v
}
define void @set110(i32 %v) {
  store i32 %v, ptr @g110, align 4
  ret void
}
define i32 @get110() {
  %v = load i32, ptr @g110, align 4
  ret i32 %v
}
define void @set111(i32 %v) {
  store i32 %v, ptr @g111, align 4
  ret void
}
define i32 @get111() {
  %v = load i32, ptr @g111, align 4
  ret i32 %v
}
define void @set112(i32 %v) {
  store i32 %v, ptr @g112, align 4
  ret void
}
define i32 @get112() {
  %v = load i32, ptr @g112, align 4
  ret i32 %v
}
define void @set113(i32 %v) {
  store i32 %v, ptr @g113, align 4
  ret void
}
define i32 @get113() {
  %v = load i32, ptr @g113, align 4
  ret i32 %v
}
define void @set114(i32 %v) {
  store i32 %v, ptr @g114, align 4
  ret void
}
define i32 @get114() {
  %v = load i32, ptr @g114, align 4
  ret i32 %v
}
define void @set115(i32 %v) {
  store i32 %v, ptr @g115, align 4
  ret void
}
define i32 @get115() {
  %v = load i32, ptr @g115, align 4
  ret i32 %v
}
define void @set116(i32 %v) {
  store i32 %v, ptr @g116, align 4
  ret void
}
define i32 @get116() {
  %v = load i32, ptr @g116, align 4
  ret i32 %v
}
define void @set117(i32 %v) {
  store i32 %v, ptr @g117, align 4
  ret void
}
define i32 @get117() {
  %v = load i32, ptr @g117, align 4
  ret i32 %v
}
define void @set118(i32 %v) {
  store i32 %v, ptr @g118, align 4
  ret void
}
define i32 @get118() {
  %v = load i32, ptr @g118, align 4
  ret i32 %v
}
define void @set119(i32 %v) {
  store i32 %v, ptr @g119, align 4
  ret void
}
define i32 @get119() {
  %v = load i32, ptr @g119, align 4
  ret i32 %v
}
define void @set120(i32 %v) {
  store i32 %v, ptr @g120, align 4
  ret void
}
define i32 @get120() {
  %v = load i32, ptr @g120, align 4
  ret i32 %v
}
define void @set121(i32 %v) {
  store i32 %v, ptr @g121, align 4
  ret void
}
define i32 @get121() {
  %v = load i32, ptr @g121, align 4
  ret i32 %v
}
define void @set122(i32 %v) {
  store i32 %v, ptr @g122, align 4
  ret void
}
define i32 @get122() {
  %v = load i32, ptr @g122, align 4
  ret i32 %v
}
define void @set123(i32 %v) {
  store i32 %v, ptr @g123, align 4
  ret void
}
define i32 @get123() {
  %v = load i32, ptr @g123, align 4
  ret i32 %v
}
define void @set124(i32 %v) {
  store i32 %v, ptr @g124, align 4
  ret void
}
define i32 @get124() {
  %v = load i32, ptr @g124, align 4
  ret i32 %v
}
define void @set125(i32 %v) {
  store i32 %v, ptr @g125, align 4
  ret void
}
define i32 @get125() {
  %v = load i32, ptr @g125, align 4
  ret i32 %v
}
define void @set126(i32 %v) {
  store i32 %v, ptr @g126, align 4
  ret void
}
define i32 @get126() {
  %v = load i32, ptr @g126, align 4
  ret i32 %v
}
define void @set127(i32 %v) {
  store i32 %v, ptr @g127, align 4
  ret void
}
define i32 @get127() {
  %v = load i32, ptr @g127, align 4
  ret i32 %v
}
define void @set128(i32 %v) {
  store i32 %v, ptr @g128, align 4
  ret void
}
define i32 @get128() {
  %v = load i32, ptr @g128, align 4
  ret i32 %v
}
define void @set129(i32 %v) {
  store i32 %v, ptr @g129, align 4
  ret void
}
define i32 @get129() {
  %v = load i32, ptr @g129, align 4
  ret i32 %v
}
define void @set130(i32 %v) {
  store i32 %v, ptr @g130, align 4
  ret void
}
define i32 @get130() {
  %v = load i32, ptr @g130, align 4
  ret i32 %v
}
define void @set131(i32 %v) {
  store i32 %v, ptr @g131, align 4
  ret void
}
define i32 @get131() {
  %v = load i32, ptr @g131, align 4
  ret i32 %v
}
define void @set132(i32 %v) {
  store i32 %v, ptr @g132, align 4
  ret void
}
define i32 @get132() {
  %v = load i32, ptr @g132, align 4
  ret i32 %v
}
define void @set133(i32 %v) {
  store i32 %v, ptr @g133, align 4
  ret void
}
define i32 @get133() {
  %v = load i32, ptr @g133, align 4
  ret i32 %v
}
define void @set134(i32 %v) {
  store i32 %v, ptr @g134, align 4
  ret void
}
define i32 @get134() {
  %v = load i32, ptr @g134, align 4
  ret i32 %v
}
define void @set135(i32 %v) {
  store i32 %v, ptr @g135, align 4
  ret void
}
define i32 @get135() {
  %v = load i32, ptr @g135, align 4
  ret i32 %v
}
define void @set136(i32 %v) {
  store i32 %v, ptr @g136, align 4
  ret void
}
define i32 @get136() {
  %v = load i32, ptr @g136, align 4
  ret i32 %v
}
define void @set137(i32 %v) {
  store i32 %v, ptr @g137, align 4
  ret void
}
define i32 @get137() {
  %v = load i32, ptr @g137, align 4
  ret i32 %v
}
define void @set138(i32 %v) {
  store i32 %v, ptr @g138, align 4
  ret void
}
define i32 @get138() {
  %v = load i32, ptr @g138, align 4
  ret i32 %v
}
define void @set139(i32 %v) {
  store i32 %v, ptr @g139, align 4
  ret void
}
define i32 @get139() {
  %v = load i32, ptr @g139, align 4
  ret i32 %v
}
define void @set140(i32 %v) {
  store i32 %v, ptr @g140, align 4
  ret void
}
define i32 @get140() {
  %v = load i32, ptr @g140, align 4
  ret i32 %v
}
define void @set141(i32 %v) {
  store i32 %v, ptr @g141, align 4
  ret void
}
define i32 @get141() {
  %v = load i32, ptr @g141, align 4
  ret i32 %v
}
define void @set142(i32 %v) {
  store i32 %v, ptr @g142, align 4
  ret void
}
define i32 @get142() {
  %v = load i32, ptr @g142, align 4
  ret i32 %v
}
define void @set143(i32 %v) {
  store i32 %v, ptr @g143, align 4
  ret void
}
define i32 @get143() {
  %v = load i32, ptr @g143, align 4
  ret i32 %v
}
define void @set144(i32 %v) {
  store i32 %v, ptr @g144, align 4
  ret void
}
define i32 @get144() {
  %v = load i32, ptr @g144, align 4
  ret i32 %v
}
define void @set145(i32 %v) {
  store i32 %v, ptr @g145, align 4
  ret void
}
define i32 @get145() {
  %v = load i32, ptr @g145, align 4
  ret i32 %v
}
define void @set146(i32 %v) {
  store i32 %v, ptr @g146, align 4
  ret void
}
define i32 @get146() {
  %v = load i32, ptr @g146, align 4
  ret i32 %v
}
define void @set147(i32 %v) {
  store i32 %v, ptr @g147, align 4
  ret void
}
define i32 @get147() {
  %v = load i32, ptr @g147, align 4
  ret i32 %v
}
define void @set148(i32 %v) {
  store i32 %v, ptr @g148, align 4
  ret void
}
define i32 @get148() {
  %v = load i32, ptr @g148, align 4
  ret i32 %v
}
define void @set149(i32 %v) {
  store i32 %v, ptr @g149, align 4
  ret void
}
define i32 @get149() {
  %v = load i32, ptr @g149, align 4
  ret i32 %v
}
define void @set150(i32 %v) {
  store i32 %v, ptr @g150, align 4
  ret void
}
define i32 @get150() {
  %v = load i32, ptr @g150, align 4
  ret i32 %v
}
define void @set151(i32 %v) {
  store i32 %v, ptr @g151, align 4
  ret void
}
define i32 @get151() {
  %v = load i32, ptr @g151, align 4
  ret i32 %v
}
define void @set152(i32 %v) {
  store i32 %v, ptr @g152, align 4
  ret void
}
define i32 @get152() {
  %v = load i32, ptr @g152, align 4
  ret i32 %v
}
define void @set153(i32 %v) {
  store i32 %v, ptr @g153, align 4
  ret void
}
define i32 @get153() {
  %v = load i32, ptr @g153, align 4
  ret i32 %v
}
define void @set154(i32 %v) {
  store i32 %v, ptr @g154, align 4
  ret void
}
define i32 @get154() {
  %v = load i32, ptr @g154, align 4
  ret i32 %v
}
define void @set155(i32 %v) {
  store i32 %v, ptr @g155, align 4
  ret void
}
define i32 @get155() {
  %v = load i32, ptr @g155, align 4
  ret i32 %v
}
define void @set156(i32 %v) {
  store i32 %v, ptr @g156, align 4
  ret void
}
define i32 @get156() {
  %v = load i32, ptr @g156, align 4
  ret i32 %v
}
define void @set157(i32 %v) {
  store i32 %v, ptr @g157, align 4
  ret void
}
define i32 @get157() {
  %v = load i32, ptr @g157, align 4
  ret i32 %v
}
define void @set158(i32 %v) {
  store i32 %v, ptr @g158, align 4
  ret void
}
define i32 @get158() {
  %v = load i32, ptr @g158, align 4
  ret i32 %v
}
define void @set159(i32 %v) {
  store i32 %v, ptr @g159, align 4
  ret void
}
define i32 @get159() {
  %v = load i32, ptr @g159, align 4
  ret i32 %v
}
define void @set160(i32 %v) {
  store i32 %v, ptr @g160, align 4
  ret void
}
define i32 @get160() {
  %v = load i32, ptr @g160, align 4
  ret i32 %v
}
define void @set161(i32 %v) {
  store i32 %v, ptr @g161, align 4
  ret void
}
define i32 @get161() {
  %v = load i32, ptr @g161, align 4
  ret i32 %v
}
define void @set162(i32 %v) {
  store i32 %v, ptr @g162, align 4
  ret void
}
define i32 @get162() {
  %v = load i32, ptr @g162, align 4
  ret i32 %v
}
define void @set163(i32 %v) {
  store i32 %v, ptr @g163, align 4
  ret void
}
define i32 @get163() {
  %v = load i32, ptr @g163, align 4
  ret i32 %v
}
define void @set164(i32 %v) {
  store i32 %v, ptr @g164, align 4
  ret void
}
define i32 @get164() {
  %v = load i32, ptr @g164, align 4
  ret i32 %v
}
define void @set165(i32 %v) {
  store i32 %v, ptr @g165, align 4
  ret void
}
define i32 @get165() {
  %v = load i32, ptr @g165, align 4
  ret i32 %v
}
define void @set166(i32 %v) {
  store i32 %v, ptr @g166, align 4
  ret void
}
define i32 @get166() {
  %v = load i32, ptr @g166, align 4
  ret i32 %v
}
define void @set167(i32 %v) {
  store i32 %v, ptr @g167, align 4
  ret void
}
define i32 @get167() {
  %v = load i32, ptr @g167, align 4
  ret i32 %v
}
define void @set168(i32 %v) {
  store i32 %v, ptr @g168, align 4
  ret void
}
define i32 @get168() {
  %v = load i32, ptr @g168, align 4
  ret i32 %v
}
define void @set169(i32 %v) {
  store i32 %v, ptr @g169, align 4
  ret void
}
define i32 @get169() {
  %v = load i32, ptr @g169, align 4
  ret i32 %v
}
define void @set170(i32 %v) {
  store i32 %v, ptr @g170, align 4
  ret void
}
define i32 @get170() {
  %v = load i32, ptr @g170, align 4
  ret i32 %v
}
define void @set171(i32 %v) {
  store i32 %v, ptr @g171, align 4
  ret void
}
define i32 @get171() {
  %v = load i32, ptr @g171, align 4
  ret i32 %v
}
define void @set172(i32 %v) {
  store i32 %v, ptr @g172, align 4
  ret void
}
define i32 @get172() {
  %v = load i32, ptr @g172, align 4
  ret i32 %v
}
define void @set173(i32 %v) {
  store i32 %v, ptr @g173, align 4
  ret void
}
define i32 @get173() {
  %v = load i32, ptr @g173, align 4
  ret i32 %v
}
define void @set174(i32 %v) {
  store i32 %v, ptr @g174, align 4
  ret void
}
define i32 @get174() {
  %v = load i32, ptr @g174, align 4
  ret i32 %v
}
define void @set175(i32 %v) {
  store i32 %v, ptr @g175, align 4
  ret void
}
define i32 @get175() {
  %v = load i32, ptr @g175, align 4
  ret i32 %v
}
define void @set176(i32 %v) {
  store i32 %v, ptr @g176, align 4
  ret void
}
define i32 @get176() {
  %v = load i32, ptr @g176, align 4
  ret i32 %v
}
define void @set177(i32 %v) {
  store i32 %v, ptr @g177, align 4
  ret void
}
define i32 @get177() {
  %v = load i32, ptr @g177, align 4
  ret i32 %v
}
define void @set178(i32 %v) {
  store i32 %v, ptr @g178, align 4
  ret void
}
define i32 @get178() {
  %v = load i32, ptr @g178, align 4
  ret i32 %v
}
define void @set179(i32 %v) {
  store i32 %v, ptr @g179, align 4
  ret void
}
define i32 @get179() {
  %v = load i32, ptr @g179, align 4
  ret i32 %v
}
define void @set180(i32 %v) {
  store i32 %v, ptr @g180, align 4
  ret void
}
define i32 @get180() {
  %v = load i32, ptr @g180, align 4
  ret i32 %v
}
define void @set181(i32 %v) {
  store i32 %v, ptr @g181, align 4
  ret void
}
define i32 @get181() {
  %v = load i32, ptr @g181, align 4
  ret i32 %v
}
define void @set182(i32 %v) {
  store i32 %v, ptr @g182, align 4
  ret void
}
define i32 @get182() {
  %v = load i32, ptr @g182, align 4
  ret i32 %v
}
define void @set183(i32 %v) {
  store i32 %v, ptr @g183, align 4
  ret void
}
define i32 @get183() {
  %v = load i32, ptr @g183, align 4
  ret i32 %v
}
define void @set184(i32 %v) {
  store i32 %v, ptr @g184, align 4
  ret void
}
define i32 @get184() {
  %v = load i32, ptr @g184, align 4
  ret i32 %v
}
define void @set185(i32 %v) {
  store i32 %v, ptr @g185, align 4
  ret void
}
define i32 @get185() {
  %v = load i32, ptr @g185, align 4
  ret i32 %v
}
define void @set186(i32 %v) {
  store i32 %v, ptr @g186, align 4
  ret void
}
define i32 @get186() {
  %v = load i32, ptr @g186, align 4
  ret i32 %v
}
define void @set187(i32 %v) {
  store i32 %v, ptr @g187, align 4
  ret void
}
define i32 @get187() {
  %v = load i32, ptr @g187, align 4
  ret i32 %v
}
define void @set188(i32 %v) {
  store i32 %v, ptr @g188, align 4
  ret void
}
define i32 @get188() {
  %v = load i32, ptr @g188, align 4
  ret i32 %v
}
define void @set189(i32 %v) {
  store i32 %v, ptr @g189, align 4
  ret void
}
define i32 @get189() {
  %v = load i32, ptr @g189, align 4
  ret i32 %v
}
define void @set190(i32 %v) {
  store i32 %v, ptr @g190, align 4
  ret void
}
define i32 @get190() {
  %v = load i32, ptr @g190, align 4
  ret i32 %v
}
define void @set191(i32 %v) {
  store i32 %v, ptr @g191, align 4
  ret void
}
define i32 @get191() {
  %v = load i32, ptr @g191, align 4
  ret i32 %v
}
define void @set192(i32 %v) {
  store i32 %v, ptr @g192, align 4
  ret void
}
define i32 @get192() {
  %v = load i32, ptr @g192, align 4
  ret i32 %v
}
define void @set193(i32 %v) {
  store i32 %v, ptr @g193, align 4
  ret void
}
define i32 @get193() {
  %v = load i32, ptr @g193, align 4
  ret i32 %v
}
define void @set194(i32 %v) {
  store i32 %v, ptr @g194, align 4
  ret void
}
define i32 @get194() {
  %v = load i32, ptr @g194, align 4
  ret i32 %v
}
define void @set195(i32 %v) {
  store i32 %v, ptr @g195, align 4
  ret void
}
define i32 @get195() {
  %v = load i32, ptr @g195, align 4
  ret i32 %v
}
define void @set196(i32 %v) {
  store i32 %v, ptr @g196, align 4
  ret void
}
define i32 @get196() {
  %v = load i32, ptr @g196, align 4
  ret i32 %v
}
define void @set197(i32 %v) {
  store i32 %v, ptr @g197, align 4
  ret void
}
define i32 @get197() {
  %v = load i32, ptr @g197, align 4
  ret i32 %v
}
define void @set198(i32 %v) {
  store i32 %v, ptr @g198, align 4
  ret void
}
define i32 @get198() {
  %v = load i32, ptr @g198, align 4
  ret i32 %v
}
define void @set199(i32 %v) {
  store i32 %v, ptr @g199, align 4
  ret void
}
define i32 @get199() {
  %v = load i32, ptr @g199, align 4
  ret i32 %v
}
define void @set200(i32 %v) {
  store i32 %v, ptr @g200, align 4
  ret void
}
define i32 @get200() {
  %v = load i32, ptr @g200, align 4
  ret i32 %v
}
define void @set201(i32 %v) {
  store i32 %v, ptr @g201, align 4
  ret void
}
define i32 @get201() {
  %v = load i32, ptr @g201, align 4
  ret i32 %v
}
define void @set202(i32 %v) {
  store i32 %v, ptr @g202, align 4
  ret void
}
define i32 @get202() {
  %v = load i32, ptr @g202, align 4
  ret i32 %v
}
define void @set203(i32 %v) {
  store i32 %v, ptr @g203, align 4
  ret void
}
define i32 @get203() {
  %v = load i32, ptr @g203, align 4
  ret i32 %v
}
define void @set204(i32 %v) {
  store i32 %v, ptr @g204, align 4
  ret void
}
define i32 @get204() {
  %v = load i32, ptr @g204, align 4
  ret i32 %v
}
define void @set205(i32 %v) {
  store i32 %v, ptr @g205, align 4
  ret void
}
define i32 @get205() {
  %v = load i32, ptr @g205, align 4
  ret i32 %v
}
define void @set206(i32 %v) {
  store i32 %v, ptr @g206, align 4
  ret void
}
define i32 @get206() {
  %v = load i32, ptr @g206, align 4
  ret i32 %v
}
define void @set207(i32 %v) {
  store i32 %v, ptr @g207, align 4
  ret void
}
define i32 @get207() {
  %v = load i32, ptr @g207, align 4
  ret i32 %v
}
define void @set208(i32 %v) {
  store i32 %v, ptr @g208, align 4
  ret void
}
define i32 @get208() {
  %v = load i32, ptr @g208, align 4
  ret i32 %v
}
define void @set209(i32 %v) {
  store i32 %v, ptr @g209, align 4
  ret void
}
define i32 @get209() {
  %v = load i32, ptr @g209, align 4
  ret i32 %v
}
define void @set210(i32 %v) {
  store i32 %v, ptr @g210, align 4
  ret void
}
define i32 @get210() {
  %v = load i32, ptr @g210, align 4
  ret i32 %v
}
define void @set211(i32 %v) {
  store i32 %v, ptr @g211, align 4
  ret void
}
define i32 @get211() {
  %v = load i32, ptr @g211, align 4
  ret i32 %v
}
define void @set212(i32 %v) {
  store i32 %v, ptr @g212, align 4
  ret void
}
define i32 @get212() {
  %v = load i32, ptr @g212, align 4
  ret i32 %v
}
define void @set213(i32 %v) {
  store i32 %v, ptr @g213, align 4
  ret void
}
define i32 @get213() {
  %v = load i32, ptr @g213, align 4
  ret i32 %v
}
define void @set214(i32 %v) {
  store i32 %v, ptr @g214, align 4
  ret void
}
define i32 @get214() {
  %v = load i32, ptr @g214, align 4
  ret i32 %v
}
define void @set215(i32 %v) {
  store i32 %v, ptr @g215, align 4
  ret void
}
define i32 @get215() {
  %v = load i32, ptr @g215, align 4
  ret i32 %v
}
define void @set216(i32 %v) {
  store i32 %v, ptr @g216, align 4
  ret void
}
define i32 @get216() {
  %v = load i32, ptr @g216, align 4
  ret i32 %v
}
define void @set217(i32 %v) {
  store i32 %v, ptr @g217, align 4
  ret void
}
define i32 @get217() {
  %v = load i32, ptr @g217, align 4
  ret i32 %v
}
define void @set218(i32 %v) {
  store i32 %v, ptr @g218, align 4
  ret void
}
define i32 @get218() {
  %v = load i32, ptr @g218, align 4
  ret i32 %v
}
define void @set219(i32 %v) {
  store i32 %v, ptr @g219, align 4
  ret void
}
define i32 @get219() {
  %v = load i32, ptr @g219, align 4
  ret i32 %v
}
define void @set220(i32 %v) {
  store i32 %v, ptr @g220, align 4
  ret void
}
define i32 @get220() {
  %v = load i32, ptr @g220, align 4
  ret i32 %v
}
define void @set221(i32 %v) {
  store i32 %v, ptr @g221, align 4
  ret void
}
define i32 @get221() {
  %v = load i32, ptr @g221, align 4
  ret i32 %v
}
define void @set222(i32 %v) {
  store i32 %v, ptr @g222, align 4
  ret void
}
define i32 @get222() {
  %v = load i32, ptr @g222, align 4
  ret i32 %v
}
define void @set223(i32 %v) {
  store i32 %v, ptr @g223, align 4
  ret void
}
define i32 @get223() {
  %v = load i32, ptr @g223, align 4
  ret i32 %v
}
define void @set224(i32 %v) {
  store i32 %v, ptr @g224, align 4
  ret void
}
define i32 @get224() {
  %v = load i32, ptr @g224, align 4
  ret i32 %v
}
define void @set225(i32 %v) {
  store i32 %v, ptr @g225, align 4
  ret void
}
define i32 @get225() {
  %v = load i32, ptr @g225, align 4
  ret i32 %v
}
define void @set226(i32 %v) {
  store i32 %v, ptr @g226, align 4
  ret void
}
define i32 @get226() {
  %v = load i32, ptr @g226, align 4
  ret i32 %v
}
define void @set227(i32 %v) {
  store i32 %v, ptr @g227, align 4
  ret void
}
define i32 @get227() {
  %v = load i32, ptr @g227, align 4
  ret i32 %v
}
define void @set228(i32 %v) {
  store i32 %v, ptr @g228, align 4
  ret void
}
define i32 @get228() {
  %v = load i32, ptr @g228, align 4
  ret i32 %v
}
define void @set229(i32 %v) {
  store i32 %v, ptr @g229, align 4
  ret void
}
define i32 @get229() {
  %v = load i32, ptr @g229, align 4
  ret i32 %v
}
define void @set230(i32 %v) {
  store i32 %v, ptr @g230, align 4
  ret void
}
define i32 @get230() {
  %v = load i32, ptr @g230, align 4
  ret i32 %v
}
define void @set231(i32 %v) {
  store i32 %v, ptr @g231, align 4
  ret void
}
define i32 @get231() {
  %v = load i32, ptr @g231, align 4
  ret i32 %v
}
define void @set232(i32 %v) {
  store i32 %v, ptr @g232, align 4
  ret void
}
define i32 @get232() {
  %v = load i32, ptr @g232, align 4
  ret i32 %v
}
define void @set233(i32 %v) {
  store i32 %v, ptr @g233, align 4
  ret void
}
define i32 @get233() {
  %v = load i32, ptr @g233, align 4
  ret i32 %v
}
define void @set234(i32 %v) {
  store i32 %v, ptr @g234, align 4
  ret void
}
define i32 @get234() {
  %v = load i32, ptr @g234, align 4
  ret i32 %v
}
define void @set235(i32 %v) {
  store i32 %v, ptr @g235, align 4
  ret void
}
define i32 @get235() {
  %v = load i32, ptr @g235, align 4
  ret i32 %v
}
define void @set236(i32 %v) {
  store i32 %v, ptr @g236, align 4
  ret void
}
define i32 @get236() {
  %v = load i32, ptr @g236, align 4
  ret i32 %v
}
define void @set237(i32 %v) {
  store i32 %v, ptr @g237, align 4
  ret void
}
define i32 @get237() {
  %v = load i32, ptr @g237, align 4
  ret i32 %v
}
define void @set238(i32 %v) {
  store i32 %v, ptr @g238, align 4
  ret void
}
define i32 @get238() {
  %v = load i32, ptr @g238, align 4
  ret i32 %v
}
define void @set239(i32 %v) {
  store i32 %v, ptr @g239, align 4
  ret void
}
define i32 @get239() {
  %v = load i32, ptr @g239, align 4
  ret i32 %v
}
define void @set240(i32 %v) {
  store i32 %v, ptr @g240, align 4
  ret void
}
define i32 @get240() {
  %v = load i32, ptr @g240, align 4
  ret i32 %v
}
define void @set241(i32 %v) {
  store i32 %v, ptr @g241, align 4
  ret void
}
define i32 @get241() {
  %v = load i32, ptr @g241, align 4
  ret i32 %v
}
define void @set242(i32 %v) {
  store i32 %v, ptr @g242, align 4
  ret void
}
define i32 @get242() {
  %v = load i32, ptr @g242, align 4
  ret i32 %v
}
define void @set243(i32 %v) {
  store i32 %v, ptr @g243, align 4
  ret void
}
define i32 @get243() {
  %v = load i32, ptr @g243, align 4
  ret i32 %v
}
define void @set244(i32 %v) {
  store i32 %v, ptr @g244, align 4
  ret void
}
define i32 @get244() {
  %v = load i32, ptr @g244, align 4
  ret i32 %v
}
define void @set245(i32 %v) {
  store i32 %v, ptr @g245, align 4
  ret void
}
define i32 @get245() {
  %v = load i32, ptr @g245, align 4
  ret i32 %v
}
define void @set246(i32 %v) {
  store i32 %v, ptr @g246, align 4
  ret void
}
define i32 @get246() {
  %v = load i32, ptr @g246, align 4
  ret i32 %v
}
define void @set247(i32 %v) {
  store i32 %v, ptr @g247, align 4
  ret void
}
define i32 @get247() {
  %v = load i32, ptr @g247, align 4
  ret i32 %v
}
define void @set248(i32 %v) {
  store i32 %v, ptr @g248, align 4
  ret void
}
define i32 @get248() {
  %v = load i32, ptr @g248, align 4
  ret i32 %v
}
define void @set249(i32 %v) {
  store i32 %v, ptr @g249, align 4
  ret void
}
define i32 @get249() {
  %v = load i32, ptr @g249, align 4
  ret i32 %v
}
define void @set250(i32 %v) {
  store i32 %v, ptr @g250, align 4
  ret void
}
define i32 @get250() {
  %v = load i32, ptr @g250, align 4
  ret i32 %v
}
define void @set251(i32 %v) {
  store i32 %v, ptr @g251, align 4
  ret void
}
define i32 @get251() {
  %v = load i32, ptr @g251, align 4
  ret i32 %v
}
define void @set252(i32 %v) {
  store i32 %v, ptr @g252, align 4
  ret void
}
define i32 @get252() {
  %v = load i32, ptr @g252, align 4
  ret i32 %v
}
define void @set253(i32 %v) {
  store i32 %v, ptr @g253, align 4
  ret void
}
define i32 @get253() {
  %v = load i32, ptr @g253, align 4
  ret i32 %v
}
define void @set254(i32 %v) {
  store i32 %v, ptr @g254, align 4
  ret void
}
define i32 @get254() {
  %v = load i32, ptr @g254, align 4
  ret i32 %v
}
define void @set255(i32 %v) {
  store i32 %v, ptr @g255, align 4
  ret void
}
define i32 @get255() {
  %v = load i32, ptr @g255, align 4
  ret i32 %v
}
define void @set256(i32 %v) {
  store i32 %v, ptr @g256, align 4
  ret void
}
define i32 @get256() {
  %v = load i32, ptr @g256, align 4
  ret i32 %v
}
define void @set257(i32 %v) {
  store i32 %v, ptr @g257, align 4
  ret void
}
define i32 @get257() {
  %v = load i32, ptr @g257, align 4
  ret i32 %v
}
define void @set258(i32 %v) {
  store i32 %v, ptr @g258, align 4
  ret void
}
define i32 @get258() {
  %v = load i32, ptr @g258, align 4
  ret i32 %v
}
define void @set259(i32 %v) {
  store i32 %v, ptr @g259, align 4
  ret void
}
define i32 @get259() {
  %v = load i32, ptr @g259, align 4
  ret i32 %v
}
define void @set260(i32 %v) {
  store i32 %v, ptr @g260, align 4
  ret void
}
define i32 @get260() {
  %v = load i32, ptr @g260, align 4
  ret i32 %v
}
define void @set261(i32 %v) {
  store i32 %v, ptr @g261, align 4
  ret void
}
define i32 @get261() {
  %v = load i32, ptr @g261, align 4
  ret i32 %v
}
define void @set262(i32 %v) {
  store i32 %v, ptr @g262, align 4
  ret void
}
define i32 @get262() {
  %v = load i32, ptr @g262, align 4
  ret i32 %v
}
define void @set263(i32 %v) {
  store i32 %v, ptr @g263, align 4
  ret void
}
define i32 @get263() {
  %v = load i32, ptr @g263, align 4
  ret i32 %v
}
define void @set264(i32 %v) {
  store i32 %v, ptr @g264, align 4
  ret void
}
define i32 @get264() {
  %v = load i32, ptr @g264, align 4
  ret i32 %v
}
define void @set265(i32 %v) {
  store i32 %v, ptr @g265, align 4
  ret void
}
define i32 @get265() {
  %v = load i32, ptr @g265, align 4
  ret i32 %v
}
define void @set266(i32 %v) {
  store i32 %v, ptr @g266, align 4
  ret void
}
define i32 @get266() {
  %v = load i32, ptr @g266, align 4
  ret i32 %v
}
define void @set267(i32 %v) {
  store i32 %v, ptr @g267, align 4
  ret void
}
define i32 @get267() {
  %v = load i32, ptr @g267, align 4
  ret i32 %v
}
define void @set268(i32 %v) {
  store i32 %v, ptr @g268, align 4
  ret void
}
define i32 @get268() {
  %v = load i32, ptr @g268, align 4
  ret i32 %v
}
define void @set269(i32 %v) {
  store i32 %v, ptr @g269, align 4
  ret void
}
define i32 @get269() {
  %v = load i32, ptr @g269, align 4
  ret i32 %v
}
define void @set270(i32 %v) {
  store i32 %v, ptr @g270, align 4
  ret void
}
define i32 @get270() {
  %v = load i32, ptr @g270, align 4
  ret i32 %v
}
define void @set271(i32 %v) {
  store i32 %v, ptr @g271, align 4
  ret void
}
define i32 @get271() {
  %v = load i32, ptr @g271, align 4
  ret i32 %v
}
define void @set272(i32 %v) {
  store i32 %v, ptr @g272, align 4
  ret void
}
define i32 @get272() {
  %v = load i32, ptr @g272, align 4
  ret i32 %v
}
define void @set273(i32 %v) {
  store i32 %v, ptr @g273, align 4
  ret void
}
define i32 @get273() {
  %v = load i32, ptr @g273, align 4
  ret i32 %v
}
define void @set274(i32 %v) {
  store i32 %v, ptr @g274, align 4
  ret void
}
define i32 @get274() {
  %v = load i32, ptr @g274, align 4
  ret i32 %v
}
define void @set275(i32 %v) {
  store i32 %v, ptr @g275, align 4
  ret void
}
define i32 @get275() {
  %v = load i32, ptr @g275, align 4
  ret i32 %v
}
define void @set276(i32 %v) {
  store i32 %v, ptr @g276, align 4
  ret void
}
define i32 @get276() {
  %v = load i32, ptr @g276, align 4
  ret i32 %v
}
define void @set277(i32 %v) {
  store i32 %v, ptr @g277, align 4
  ret void
}
define i32 @get277() {
  %v = load i32, ptr @g277, align 4
  ret i32 %v
}
define void @set278(i32 %v) {
  store i32 %v, ptr @g278, align 4
  ret void
}
define i32 @get278() {
  %v = load i32, ptr @g278, align 4
  ret i32 %v
}
define void @set279(i32 %v) {
  store i32 %v, ptr @g279, align 4
  ret void
}
define i32 @get279() {
  %v = load i32, ptr @g279, align 4
  ret i32 %v
}
define void @set280(i32 %v) {
  store i32 %v, ptr @g280, align 4
  ret void
}
define i32 @get280() {
  %v = load i32, ptr @g280, align 4
  ret i32 %v
}
define void @set281(i32 %v) {
  store i32 %v, ptr @g281, align 4
  ret void
}
define i32 @get281() {
  %v = load i32, ptr @g281, align 4
  ret i32 %v
}
define void @set282(i32 %v) {
  store i32 %v, ptr @g282, align 4
  ret void
}
define i32 @get282() {
  %v = load i32, ptr @g282, align 4
  ret i32 %v
}
define void @set283(i32 %v) {
  store i32 %v, ptr @g283, align 4
  ret void
}
define i32 @get283() {
  %v = load i32, ptr @g283, align 4
  ret i32 %v
}
define void @set284(i32 %v) {
  store i32 %v, ptr @g284, align 4
  ret void
}
define i32 @get284() {
  %v = load i32, ptr @g284, align 4
  ret i32 %v
}
define void @set285(i32 %v) {
  store i32 %v, ptr @g285, align 4
  ret void
}
define i32 @get285() {
  %v = load i32, ptr @g285, align 4
  ret i32 %v
}
define void @set286(i32 %v) {
  store i32 %v, ptr @g286, align 4
  ret void
}
define i32 @get286() {
  %v = load i32, ptr @g286, align 4
  ret i32 %v
}
define void @set287(i32 %v) {
  store i32 %v, ptr @g287, align 4
  ret void
}
define i32 @get287() {
  %v = load i32, ptr @g287, align 4
  ret i32 %v
}
define void @set288(i32 %v) {
  store i32 %v, ptr @g288, align 4
  ret void
}
define i32 @get288() {
  %v = load i32, ptr @g288, align 4
  ret i32 %v
}
define void @set289(i32 %v) {
  store i32 %v, ptr @g289, align 4
  ret void
}
define i32 @get289() {
  %v = load i32, ptr @g289, align 4
  ret i32 %v
}
define void @set290(i32 %v) {
  store i32 %v, ptr @g290, align 4
  ret void
}
define i32 @get290() {
  %v = load i32, ptr @g290, align 4
  ret i32 %v
}
define void @set291(i32 %v) {
  store i32 %v, ptr @g291, align 4
  ret void
}
define i32 @get291() {
  %v = load i32, ptr @g291, align 4
  ret i32 %v
}
define void @set292(i32 %v) {
  store i32 %v, ptr @g292, align 4
  ret void
}
define i32 @get292() {
  %v = load i32, ptr @g292, align 4
  ret i32 %v
}
define void @set293(i32 %v) {
  store i32 %v, ptr @g293, align 4
  ret void
}
define i32 @get293() {
  %v = load i32, ptr @g293, align 4
  ret i32 %v
}
define void @set294(i32 %v) {
  store i32 %v, ptr @g294, align 4
  ret void
}
define i32 @get294() {
  %v = load i32, ptr @g294, align 4
  ret i32 %v
}
define void @set295(i32 %v) {
  store i32 %v, ptr @g295, align 4
  ret void
}
define i32 @get295() {
  %v = load i32, ptr @g295, align 4
  ret i32 %v
}
define void @set296(i32 %v) {
  store i32 %v, ptr @g296, align 4
  ret void
}
define i32 @get296() {
  %v = load i32, ptr @g296, align 4
  ret i32 %v
}
define void @set297(i32 %v) {
  store i32 %v, ptr @g297, align 4
  ret void
}
define i32 @get297() {
  %v = load i32, ptr @g297, align 4
  ret i32 %v
}
define void @set298(i32 %v) {
  store i32 %v, ptr @g298, align 4
  ret void
}
define i32 @get298() {
  %v = load i32, ptr @g298, align 4
  ret i32 %v
}
define void @set299(i32 %v) {
  store i32 %v, ptr @g299, align 4
  ret void
}
define i32 @get299() {
  %v = load i32, ptr @g299, align 4
  ret i32 %v
}
define void @set300(i32 %v) {
  store i32 %v, ptr @g300, align 4
  ret void
}
define i32 @get300() {
  %v = load i32, ptr @g300, align 4
  ret i32 %v
}
define void @set301(i32 %v) {
  store i32 %v, ptr @g301, align 4
  ret void
}
define i32 @get301() {
  %v = load i32, ptr @g301, align 4
  ret i32 %v
}
define void @set302(i32 %v) {
  store i32 %v, ptr @g302, align 4
  ret void
}
define i32 @get302() {
  %v = load i32, ptr @g302, align 4
  ret i32 %v
}
define void @set303(i32 %v) {
  store i32 %v, ptr @g303, align 4
  ret void
}
define i32 @get303() {
  %v = load i32, ptr @g303, align 4
  ret i32 %v
}
define void @set304(i32 %v) {
  store i32 %v, ptr @g304, align 4
  ret void
}
define i32 @get304() {
  %v = load i32, ptr @g304, align 4
  ret i32 %v
}
define void @set305(i32 %v) {
  store i32 %v, ptr @g305, align 4
  ret void
}
define i32 @get305() {
  %v = load i32, ptr @g305, align 4
  ret i32 %v
}
define void @set306(i32 %v) {
  store i32 %v, ptr @g306, align 4
  ret void
}
define i32 @get306() {
  %v = load i32, ptr @g306, align 4
  ret i32 %v
}
define void @set307(i32 %v) {
  store i32 %v, ptr @g307, align 4
  ret void
}
define i32 @get307() {
  %v = load i32, ptr @g307, align 4
  ret i32 %v
}
define void @set308(i32 %v) {
  store i32 %v, ptr @g308, align 4
  ret void
}
define i32 @get308() {
  %v = load i32, ptr @g308, align 4
  ret i32 %v
}
define void @set309(i32 %v) {
  store i32 %v, ptr @g309, align 4
  ret void
}
define i32 @get309() {
  %v = load i32, ptr @g309, align 4
  ret i32 %v
}
define void @set310(i32 %v) {
  store i32 %v, ptr @g310, align 4
  ret void
}
define i32 @get310() {
  %v = load i32, ptr @g310, align 4
  ret i32 %v
}
define void @set311(i32 %v) {
  store i32 %v, ptr @g311, align 4
  ret void
}
define i32 @get311() {
  %v = load i32, ptr @g311, align 4
  ret i32 %v
}
define void @set312(i32 %v) {
  store i32 %v, ptr @g312, align 4
  ret void
}
define i32 @get312() {
  %v = load i32, ptr @g312, align 4
  ret i32 %v
}
define void @set313(i32 %v) {
  store i32 %v, ptr @g313, align 4
  ret void
}
define i32 @get313() {
  %v = load i32, ptr @g313, align 4
  ret i32 %v
}
define void @set314(i32 %v) {
  store i32 %v, ptr @g314, align 4
  ret void
}
define i32 @get314() {
  %v = load i32, ptr @g314, align 4
  ret i32 %v
}
define void @set315(i32 %v) {
  store i32 %v, ptr @g315, align 4
  ret void
}
define i32 @get315() {
  %v = load i32, ptr @g315, align 4
  ret i32 %v
}
define void @set316(i32 %v) {
  store i32 %v, ptr @g316, align 4
  ret void
}
define i32 @get316() {
  %v = load i32, ptr @g316, align 4
  ret i32 %v
}
define void @set317(i32 %v) {
  store i32 %v, ptr @g317, align 4
  ret void
}
define i32 @get317() {
  %v = load i32, ptr @g317, align 4
  ret i32 %v
}
define void @set318(i32 %v) {
  store i32 %v, ptr @g318, align 4
  ret void
}
define i32 @get318() {
  %v = load i32, ptr @g318, align 4
  ret i32 %v
}
define void @set319(i32 %v) {
  store i32 %v, ptr @g319, align 4
  ret void
}
define i32 @get319() {
  %v = load i32, ptr @g319, align 4
  ret i32 %v
}
define void @set320(i32 %v) {
  store i32 %v, ptr @g320, align 4
  ret void
}
define i32 @get320() {
  %v = load i32, ptr @g320, align 4
  ret i32 %v
}
define void @set321(i32 %v) {
  store i32 %v, ptr @g321, align 4
  ret void
}
define i32 @get321() {
  %v = load i32, ptr @g321, align 4
  ret i32 %v
}
define void @set322(i32 %v) {
  store i32 %v, ptr @g322, align 4
  ret void
}
define i32 @get322() {
  %v = load i32, ptr @g322, align 4
  ret i32 %v
}
define void @set323(i32 %v) {
  store i32 %v, ptr @g323, align 4
  ret void
}
define i32 @get323() {
  %v = load i32, ptr @g323, align 4
  ret i32 %v
}
define void @set324(i32 %v) {
  store i32 %v, ptr @g324, align 4
  ret void
}
define i32 @get324() {
  %v = load i32, ptr @g324, align 4
  ret i32 %v
}
define void @set325(i32 %v) {
  store i32 %v, ptr @g325, align 4
  ret void
}
define i32 @get325() {
  %v = load i32, ptr @g325, align 4
  ret i32 %v
}
define void @set326(i32 %v) {
  store i32 %v, ptr @g326, align 4
  ret void
}
define i32 @get326() {
  %v = load i32, ptr @g326, align 4
  ret i32 %v
}
define void @set327(i32 %v) {
  store i32 %v, ptr @g327, align 4
  ret void
}
define i32 @get327() {
  %v = load i32, ptr @g327, align 4
  ret i32 %v
}
define void @set328(i32 %v) {
  store i32 %v, ptr @g328, align 4
  ret void
}
define i32 @get328() {
  %v = load i32, ptr @g328, align 4
  ret i32 %v
}
define void @set329(i32 %v) {
  store i32 %v, ptr @g329, align 4
  ret void
}
define i32 @get329() {
  %v = load i32, ptr @g329, align 4
  ret i32 %v
}
define void @set330(i32 %v) {
  store i32 %v, ptr @g330, align 4
  ret void
}
define i32 @get330() {
  %v = load i32, ptr @g330, align 4
  ret i32 %v
}
define void @set331(i32 %v) {
  store i32 %v, ptr @g331, align 4
  ret void
}
define i32 @get331() {
  %v = load i32, ptr @g331, align 4
  ret i32 %v
}
define void @set332(i32 %v) {
  store i32 %v, ptr @g332, align 4
  ret void
}
define i32 @get332() {
  %v = load i32, ptr @g332, align 4
  ret i32 %v
}
define void @set333(i32 %v) {
  store i32 %v, ptr @g333, align 4
  ret void
}
define i32 @get333() {
  %v = load i32, ptr @g333, align 4
  ret i32 %v
}
define void @set334(i32 %v) {
  store i32 %v, ptr @g334, align 4
  ret void
}
define i32 @get334() {
  %v = load i32, ptr @g334, align 4
  ret i32 %v
}
define void @set335(i32 %v) {
  store i32 %v, ptr @g335, align 4
  ret void
}
define i32 @get335() {
  %v = load i32, ptr @g335, align 4
  ret i32 %v
}
define void @set336(i32 %v) {
  store i32 %v, ptr @g336, align 4
  ret void
}
define i32 @get336() {
  %v = load i32, ptr @g336, align 4
  ret i32 %v
}
define void @set337(i32 %v) {
  store i32 %v, ptr @g337, align 4
  ret void
}
define i32 @get337() {
  %v = load i32, ptr @g337, align 4
  ret i32 %v
}
define void @set338(i32 %v) {
  store i32 %v, ptr @g338, align 4
  ret void
}
define i32 @get338() {
  %v = load i32, ptr @g338, align 4
  ret i32 %v
}
define void @set339(i32 %v) {
  store i32 %v, ptr @g339, align 4
  ret void
}
define i32 @get339() {
  %v = load i32, ptr @g339, align 4
  ret i32 %v
}
define void @set340(i32 %v) {
  store i32 %v, ptr @g340, align 4
  ret void
}
define i32 @get340() {
  %v = load i32, ptr @g340, align 4
  ret i32 %v
}
define void @set341(i32 %v) {
  store i32 %v, ptr @g341, align 4
  ret void
}
define i32 @get341() {
  %v = load i32, ptr @g341, align 4
  ret i32 %v
}
define void @set342(i32 %v) {
  store i32 %v, ptr @g342, align 4
  ret void
}
define i32 @get342() {
  %v = load i32, ptr @g342, align 4
  ret i32 %v
}
define void @set343(i32 %v) {
  store i32 %v, ptr @g343, align 4
  ret void
}
define i32 @get343() {
  %v = load i32, ptr @g343, align 4
  ret i32 %v
}
define void @set344(i32 %v) {
  store i32 %v, ptr @g344, align 4
  ret void
}
define i32 @get344() {
  %v = load i32, ptr @g344, align 4
  ret i32 %v
}
define void @set345(i32 %v) {
  store i32 %v, ptr @g345, align 4
  ret void
}
define i32 @get345() {
  %v = load i32, ptr @g345, align 4
  ret i32 %v
}
define void @set346(i32 %v) {
  store i32 %v, ptr @g346, align 4
  ret void
}
define i32 @get346() {
  %v = load i32, ptr @g346, align 4
  ret i32 %v
}
define void @set347(i32 %v) {
  store i32 %v, ptr @g347, align 4
  ret void
}
define i32 @get347() {
  %v = load i32, ptr @g347, align 4
  ret i32 %v
}
define void @set348(i32 %v) {
  store i32 %v, ptr @g348, align 4
  ret void
}
define i32 @get348() {
  %v = load i32, ptr @g348, align 4
  ret i32 %v
}
define void @set349(i32 %v) {
  store i32 %v, ptr @g349, align 4
  ret void
}
define i32 @get349() {
  %v = load i32, ptr @g349, align 4
  ret i32 %v
}
define void @set350(i32 %v) {
  store i32 %v, ptr @g350, align 4
  ret void
}
define i32 @get350() {
  %v = load i32, ptr @g350, align 4
  ret i32 %v
}
define void @set351(i32 %v) {
  store i32 %v, ptr @g351, align 4
  ret void
}
define i32 @get351() {
  %v = load i32, ptr @g351, align 4
  ret i32 %v
}
define void @set352(i32 %v) {
  store i32 %v, ptr @g352, align 4
  ret void
}
define i32 @get352() {
  %v = load i32, ptr @g352, align 4
  ret i32 %v
}
define void @set353(i32 %v) {
  store i32 %v, ptr @g353, align 4
  ret void
}
define i32 @get353() {
  %v = load i32, ptr @g353, align 4
  ret i32 %v
}
define void @set354(i32 %v) {
  store i32 %v, ptr @g354, align 4
  ret void
}
define i32 @get354() {
  %v = load i32, ptr @g354, align 4
  ret i32 %v
}
define void @set355(i32 %v) {
  store i32 %v, ptr @g355, align 4
  ret void
}
define i32 @get355() {
  %v = load i32, ptr @g355, align 4
  ret i32 %v
}
define void @set356(i32 %v) {
  store i32 %v, ptr @g356, align 4
  ret void
}
define i32 @get356() {
  %v = load i32, ptr @g356, align 4
  ret i32 %v
}
define void @set357(i32 %v) {
  store i32 %v, ptr @g357, align 4
  ret void
}
define i32 @get357() {
  %v = load i32, ptr @g357, align 4
  ret i32 %v
}
define void @set358(i32 %v) {
  store i32 %v, ptr @g358, align 4
  ret void
}
define i32 @get358() {
  %v = load i32, ptr @g358, align 4
  ret i32 %v
}
define void @set359(i32 %v) {
  store i32 %v, ptr @g359, align 4
  ret void
}
define i32 @get359() {
  %v = load i32, ptr @g359, align 4
  ret i32 %v
}
define void @set360(i32 %v) {
  store i32 %v, ptr @g360, align 4
  ret void
}
define i32 @get360() {
  %v = load i32, ptr @g360, align 4
  ret i32 %v
}
define void @set361(i32 %v) {
  store i32 %v, ptr @g361, align 4
  ret void
}
define i32 @get361() {
  %v = load i32, ptr @g361, align 4
  ret i32 %v
}
define void @set362(i32 %v) {
  store i32 %v, ptr @g362, align 4
  ret void
}
define i32 @get362() {
  %v = load i32, ptr @g362, align 4
  ret i32 %v
}
define void @set363(i32 %v) {
  store i32 %v, ptr @g363, align 4
  ret void
}
define i32 @get363() {
  %v = load i32, ptr @g363, align 4
  ret i32 %v
}
define void @set364(i32 %v) {
  store i32 %v, ptr @g364, align 4
  ret void
}
define i32 @get364() {
  %v = load i32, ptr @g364, align 4
  ret i32 %v
}
define void @set365(i32 %v) {
  store i32 %v, ptr @g365, align 4
  ret void
}
define i32 @get365() {
  %v = load i32, ptr @g365, align 4
  ret i32 %v
}
define void @set366(i32 %v) {
  store i32 %v, ptr @g366, align 4
  ret void
}
define i32 @get366() {
  %v = load i32, ptr @g366, align 4
  ret i32 %v
}
define void @set367(i32 %v) {
  store i32 %v, ptr @g367, align 4
  ret void
}
define i32 @get367() {
  %v = load i32, ptr @g367, align 4
  ret i32 %v
}
define void @set368(i32 %v) {
  store i32 %v, ptr @g368, align 4
  ret void
}
define i32 @get368() {
  %v = load i32, ptr @g368, align 4
  ret i32 %v
}
define void @set369(i32 %v) {
  store i32 %v, ptr @g369, align 4
  ret void
}
define i32 @get369() {
  %v = load i32, ptr @g369, align 4
  ret i32 %v
}
define void @set370(i32 %v) {
  store i32 %v, ptr @g370, align 4
  ret void
}
define i32 @get370() {
  %v = load i32, ptr @g370, align 4
  ret i32 %v
}
define void @set371(i32 %v) {
  store i32 %v, ptr @g371, align 4
  ret void
}
define i32 @get371() {
  %v = load i32, ptr @g371, align 4
  ret i32 %v
}
define void @set372(i32 %v) {
  store i32 %v, ptr @g372, align 4
  ret void
}
define i32 @get372() {
  %v = load i32, ptr @g372, align 4
  ret i32 %v
}
define void @set373(i32 %v) {
  store i32 %v, ptr @g373, align 4
  ret void
}
define i32 @get373() {
  %v = load i32, ptr @g373, align 4
  ret i32 %v
}
define void @set374(i32 %v) {
  store i32 %v, ptr @g374, align 4
  ret void
}
define i32 @get374() {
  %v = load i32, ptr @g374, align 4
  ret i32 %v
}
define void @set375(i32 %v) {
  store i32 %v, ptr @g375, align 4
  ret void
}
define i32 @get375() {
  %v = load i32, ptr @g375, align 4
  ret i32 %v
}
define void @set376(i32 %v) {
  store i32 %v, ptr @g376, align 4
  ret void
}
define i32 @get376() {
  %v = load i32, ptr @g376, align 4
  ret i32 %v
}
define void @set377(i32 %v) {
  store i32 %v, ptr @g377, align 4
  ret void
}
define i32 @get377() {
  %v = load i32, ptr @g377, align 4
  ret i32 %v
}
define void @set378(i32 %v) {
  store i32 %v, ptr @g378, align 4
  ret void
}
define i32 @get378() {
  %v = load i32, ptr @g378, align 4
  ret i32 %v
}
define void @set379(i32 %v) {
  store i32 %v, ptr @g379, align 4
  ret void
}
define i32 @get379() {
  %v = load i32, ptr @g379, align 4
  ret i32 %v
}
define void @set380(i32 %v) {
  store i32 %v, ptr @g380, align 4
  ret void
}
define i32 @get380() {
  %v = load i32, ptr @g380, align 4
  ret i32 %v
}
define void @set381(i32 %v) {
  store i32 %v, ptr @g381, align 4
  ret void
}
define i32 @get381() {
  %v = load i32, ptr @g381, align 4
  ret i32 %v
}
define void @set382(i32 %v) {
  store i32 %v, ptr @g382, align 4
  ret void
}
define i32 @get382() {
  %v = load i32, ptr @g382, align 4
  ret i32 %v
}
define void @set383(i32 %v) {
  store i32 %v, ptr @g383, align 4
  ret void
}
define i32 @get383() {
  %v = load i32, ptr @g383, align 4
  ret i32 %v
}
define void @set384(i32 %v) {
  store i32 %v, ptr @g384, align 4
  ret void
}
define i32 @get384() {
  %v = load i32, ptr @g384, align 4
  ret i32 %v
}
define void @set385(i32 %v) {
  store i32 %v, ptr @g385, align 4
  ret void
}
define i32 @get385() {
  %v = load i32, ptr @g385, align 4
  ret i32 %v
}
define void @set386(i32 %v) {
  store i32 %v, ptr @g386, align 4
  ret void
}
define i32 @get386() {
  %v = load i32, ptr @g386, align 4
  ret i32 %v
}
define void @set387(i32 %v) {
  store i32 %v, ptr @g387, align 4
  ret void
}
define i32 @get387() {
  %v = load i32, ptr @g387, align 4
  ret i32 %v
}
define void @set388(i32 %v) {
  store i32 %v, ptr @g388, align 4
  ret void
}
define i32 @get388() {
  %v = load i32, ptr @g388, align 4
  ret i32 %v
}
define void @set389(i32 %v) {
  store i32 %v, ptr @g389, align 4
  ret void
}
define i32 @get389() {
  %v = load i32, ptr @g389, align 4
  ret i32 %v
}
define void @set390(i32 %v) {
  store i32 %v, ptr @g390, align 4
  ret void
}
define i32 @get390() {
  %v = load i32, ptr @g390, align 4
  ret i32 %v
}
define void @set391(i32 %v) {
  store i32 %v, ptr @g391, align 4
  ret void
}
define i32 @get391() {
  %v = load i32, ptr @g391, align 4
  ret i32 %v
}
define void @set392(i32 %v) {
  store i32 %v, ptr @g392, align 4
  ret void
}
define i32 @get392() {
  %v = load i32, ptr @g392, align 4
  ret i32 %v
}
define void @set393(i32 %v) {
  store i32 %v, ptr @g393, align 4
  ret void
}
define i32 @get393() {
  %v = load i32, ptr @g393, align 4
  ret i32 %v
}
define void @set394(i32 %v) {
  store i32 %v, ptr @g394, align 4
  ret void
}
define i32 @get394() {
  %v = load i32, ptr @g394, align 4
  ret i32 %v
}
define void @set395(i32 %v) {
  store i32 %v, ptr @g395, align 4
  ret void
}
define i32 @get395() {
  %v = load i32, ptr @g395, align 4
  ret i32 %v
}
define void @set396(i32 %v) {
  store i32 %v, ptr @g396, align 4
  ret void
}
define i32 @get396() {
  %v = load i32, ptr @g396, align 4
  ret i32 %v
}
define void @set397(i32 %v) {
  store i32 %v, ptr @g397, align 4
  ret void
}
define i32 @get397() {
  %v = load i32, ptr @g397, align 4
  ret i32 %v
}
define void @set398(i32 %v) {
  store i32 %v, ptr @g398, align 4
  ret void
}
define i32 @get398() {
  %v = load i32, ptr @g398, align 4
  ret i32 %v
}
define void @set399(i32 %v) {
  store i32 %v, ptr @g399, align 4
  ret void
}
define i32 @get399() {
  %v = load i32, ptr @g399, align 4
  ret i32 %v
}
define void @set400(i32 %v) {
  store i32 %v, ptr @g400, align 4
  ret void
}
define i32 @get400() {
  %v = load i32, ptr @g400, align 4
  ret i32 %v
}
define void @set401(i32 %v) {
  store i32 %v, ptr @g401, align 4
  ret void
}
define i32 @get401() {
  %v = load i32, ptr @g401, align 4
  ret i32 %v
}
define void @set402(i32 %v) {
  store i32 %v, ptr @g402, align 4
  ret void
}
define i32 @get402() {
  %v = load i32, ptr @g402, align 4
  ret i32 %v
}
define void @set403(i32 %v) {
  store i32 %v, ptr @g403, align 4
  ret void
}
define i32 @get403() {
  %v = load i32, ptr @g403, align 4
  ret i32 %v
}
define void @set404(i32 %v) {
  store i32 %v, ptr @g404, align 4
  ret void
}
define i32 @get404() {
  %v = load i32, ptr @g404, align 4
  ret i32 %v
}
define void @set405(i32 %v) {
  store i32 %v, ptr @g405, align 4
  ret void
}
define i32 @get405() {
  %v = load i32, ptr @g405, align 4
  ret i32 %v
}
define void @set406(i32 %v) {
  store i32 %v, ptr @g406, align 4
  ret void
}
define i32 @get406() {
  %v = load i32, ptr @g406, align 4
  ret i32 %v
}
define void @set407(i32 %v) {
  store i32 %v, ptr @g407, align 4
  ret void
}
define i32 @get407() {
  %v = load i32, ptr @g407, align 4
  ret i32 %v
}
define void @set408(i32 %v) {
  store i32 %v, ptr @g408, align 4
  ret void
}
define i32 @get408() {
  %v = load i32, ptr @g408, align 4
  ret i32 %v
}
define void @set409(i32 %v) {
  store i32 %v, ptr @g409, align 4
  ret void
}
define i32 @get409() {
  %v = load i32, ptr @g409, align 4
  ret i32 %v
}
define void @set410(i32 %v) {
  store i32 %v, ptr @g410, align 4
  ret void
}
define i32 @get410() {
  %v = load i32, ptr @g410, align 4
  ret i32 %v
}
define void @set411(i32 %v) {
  store i32 %v, ptr @g411, align 4
  ret void
}
define i32 @get411() {
  %v = load i32, ptr @g411, align 4
  ret i32 %v
}
define void @set412(i32 %v) {
  store i32 %v, ptr @g412, align 4
  ret void
}
define i32 @get412() {
  %v = load i32, ptr @g412, align 4
  ret i32 %v
}
define void @set413(i32 %v) {
  store i32 %v, ptr @g413, align 4
  ret void
}
define i32 @get413() {
  %v = load i32, ptr @g413, align 4
  ret i32 %v
}
define void @set414(i32 %v) {
  store i32 %v, ptr @g414, align 4
  ret void
}
define i32 @get414() {
  %v = load i32, ptr @g414, align 4
  ret i32 %v
}
define void @set415(i32 %v) {
  store i32 %v, ptr @g415, align 4
  ret void
}
define i32 @get415() {
  %v = load i32, ptr @g415, align 4
  ret i32 %v
}
define void @set416(i32 %v) {
  store i32 %v, ptr @g416, align 4
  ret void
}
define i32 @get416() {
  %v = load i32, ptr @g416, align 4
  ret i32 %v
}
define void @set417(i32 %v) {
  store i32 %v, ptr @g417, align 4
  ret void
}
define i32 @get417() {
  %v = load i32, ptr @g417, align 4
  ret i32 %v
}
define void @set418(i32 %v) {
  store i32 %v, ptr @g418, align 4
  ret void
}
define i32 @get418() {
  %v = load i32, ptr @g418, align 4
  ret i32 %v
}
define void @set419(i32 %v) {
  store i32 %v, ptr @g419, align 4
  ret void
}
define i32 @get419() {
  %v = load i32, ptr @g419, align 4
  ret i32 %v
}
define void @set420(i32 %v) {
  store i32 %v, ptr @g420, align 4
  ret void
}
define i32 @get420() {
  %v = load i32, ptr @g420, align 4
  ret i32 %v
}
define void @set421(i32 %v) {
  store i32 %v, ptr @g421, align 4
  ret void
}
define i32 @get421() {
  %v = load i32, ptr @g421, align 4
  ret i32 %v
}
define void @set422(i32 %v) {
  store i32 %v, ptr @g422, align 4
  ret void
}
define i32 @get422() {
  %v = load i32, ptr @g422, align 4
  ret i32 %v
}
define void @set423(i32 %v) {
  store i32 %v, ptr @g423, align 4
  ret void
}
define i32 @get423() {
  %v = load i32, ptr @g423, align 4
  ret i32 %v
}
define void @set424(i32 %v) {
  store i32 %v, ptr @g424, align 4
  ret void
}
define i32 @get424() {
  %v = load i32, ptr @g424, align 4
  ret i32 %v
}
define void @set425(i32 %v) {
  store i32 %v, ptr @g425, align 4
  ret void
}
define i32 @get425() {
  %v = load i32, ptr @g425, align 4
  ret i32 %v
}
define void @set426(i32 %v) {
  store i32 %v, ptr @g426, align 4
  ret void
}
define i32 @get426() {
  %v = load i32, ptr @g426, align 4
  ret i32 %v
}
define void @set427(i32 %v) {
  store i32 %v, ptr @g427, align 4
  ret void
}
define i32 @get427() {
  %v = load i32, ptr @g427, align 4
  ret i32 %v
}
define void @set428(i32 %v) {
  store i32 %v, ptr @g428, align 4
  ret void
}
define i32 @get428() {
  %v = load i32, ptr @g428, align 4
  ret i32 %v
}
define void @set429(i32 %v) {
  store i32 %v, ptr @g429, align 4
  ret void
}
define i32 @get429() {
  %v = load i32, ptr @g429, align 4
  ret i32 %v
}
define void @set430(i32 %v) {
  store i32 %v, ptr @g430, align 4
  ret void
}
define i32 @get430() {
  %v = load i32, ptr @g430, align 4
  ret i32 %v
}
define void @set431(i32 %v) {
  store i32 %v, ptr @g431, align 4
  ret void
}
define i32 @get431() {
  %v = load i32, ptr @g431, align 4
  ret i32 %v
}
define void @set432(i32 %v) {
  store i32 %v, ptr @g432, align 4
  ret void
}
define i32 @get432() {
  %v = load i32, ptr @g432, align 4
  ret i32 %v
}
define void @set433(i32 %v) {
  store i32 %v, ptr @g433, align 4
  ret void
}
define i32 @get433() {
  %v = load i32, ptr @g433, align 4
  ret i32 %v
}
define void @set434(i32 %v) {
  store i32 %v, ptr @g434, align 4
  ret void
}
define i32 @get434() {
  %v = load i32, ptr @g434, align 4
  ret i32 %v
}
define void @set435(i32 %v) {
  store i32 %v, ptr @g435, align 4
  ret void
}
define i32 @get435() {
  %v = load i32, ptr @g435, align 4
  ret i32 %v
}
define void @set436(i32 %v) {
  store i32 %v, ptr @g436, align 4
  ret void
}
define i32 @get436() {
  %v = load i32, ptr @g436, align 4
  ret i32 %v
}
define void @set437(i32 %v) {
  store i32 %v, ptr @g437, align 4
  ret void
}
define i32 @get437() {
  %v = load i32, ptr @g437, align 4
  ret i32 %v
}
define void @set438(i32 %v) {
  store i32 %v, ptr @g438, align 4
  ret void
}
define i32 @get438() {
  %v = load i32, ptr @g438, align 4
  ret i32 %v
}
define void @set439(i32 %v) {
  store i32 %v, ptr @g439, align 4
  ret void
}
define i32 @get439() {
  %v = load i32, ptr @g439, align 4
  ret i32 %v
}
define void @set440(i32 %v) {
  store i32 %v, ptr @g440, align 4
  ret void
}
define i32 @get440() {
  %v = load i32, ptr @g440, align 4
  ret i32 %v
}
define void @set441(i32 %v) {
  store i32 %v, ptr @g441, align 4
  ret void
}
define i32 @get441() {
  %v = load i32, ptr @g441, align 4
  ret i32 %v
}
define void @set442(i32 %v) {
  store i32 %v, ptr @g442, align 4
  ret void
}
define i32 @get442() {
  %v = load i32, ptr @g442, align 4
  ret i32 %v
}
define void @set443(i32 %v) {
  store i32 %v, ptr @g443, align 4
  ret void
}
define i32 @get443() {
  %v = load i32, ptr @g443, align 4
  ret i32 %v
}
define void @set444(i32 %v) {
  store i32 %v, ptr @g444, align 4
  ret void
}
define i32 @get444() {
  %v = load i32, ptr @g444, align 4
  ret i32 %v
}
define void @set445(i32 %v) {
  store i32 %v, ptr @g445, align 4
  ret void
}
define i32 @get445() {
  %v = load i32, ptr @g445, align 4
  ret i32 %v
}
define void @set446(i32 %v) {
  store i32 %v, ptr @g446, align 4
  ret void
}
define i32 @get446() {
  %v = load i32, ptr @g446, align 4
  ret i32 %v
}
define void @set447(i32 %v) {
  store i32 %v, ptr @g447, align 4
  ret void
}
define i32 @get447() {
  %v = load i32, ptr @g447, align 4
  ret i32 %v
}
define void @set448(i32 %v) {
  store i32 %v, ptr @g448, align 4
  ret void
}
define i32 @get448() {
  %v = load i32, ptr @g448, align 4
  ret i32 %v
}
define void @set449(i32 %v) {
  store i32 %v, ptr @g449, align 4
  ret void
}
define i32 @get449() {
  %v = load i32, ptr @g449, align 4
  ret i32 %v
}
define void @set450(i32 %v) {
  store i32 %v, ptr @g450, align 4
  ret void
}
define i32 @get450() {
  %v = load i32, ptr @g450, align 4
  ret i32 %v
}
define void @set451(i32 %v) {
  store i32 %v, ptr @g451, align 4
  ret void
}
define i32 @get451() {
  %v = load i32, ptr @g451, align 4
  ret i32 %v
}
define void @set452(i32 %v) {
  store i32 %v, ptr @g452, align 4
  ret void
}
define i32 @get452() {
  %v = load i32, ptr @g452, align 4
  ret i32 %v
}
define void @set453(i32 %v) {
  store i32 %v, ptr @g453, align 4
  ret void
}
define i32 @get453() {
  %v = load i32, ptr @g453, align 4
  ret i32 %v
}
define void @set454(i32 %v) {
  store i32 %v, ptr @g454, align 4
  ret void
}
define i32 @get454() {
  %v = load i32, ptr @g454, align 4
  ret i32 %v
}
define void @set455(i32 %v) {
  store i32 %v, ptr @g455, align 4
  ret void
}
define i32 @get455() {
  %v = load i32, ptr @g455, align 4
  ret i32 %v
}
define void @set456(i32 %v) {
  store i32 %v, ptr @g456, align 4
  ret void
}
define i32 @get456() {
  %v = load i32, ptr @g456, align 4
  ret i32 %v
}
define void @set457(i32 %v) {
  store i32 %v, ptr @g457, align 4
  ret void
}
define i32 @get457() {
  %v = load i32, ptr @g457, align 4
  ret i32 %v
}
define void @set458(i32 %v) {
  store i32 %v, ptr @g458, align 4
  ret void
}
define i32 @get458() {
  %v = load i32, ptr @g458, align 4
  ret i32 %v
}
define void @set459(i32 %v) {
  store i32 %v, ptr @g459, align 4
  ret void
}
define i32 @get459() {
  %v = load i32, ptr @g459, align 4
  ret i32 %v
}
define void @set460(i32 %v) {
  store i32 %v, ptr @g460, align 4
  ret void
}
define i32 @get460() {
  %v = load i32, ptr @g460, align 4
  ret i32 %v
}
define void @set461(i32 %v) {
  store i32 %v, ptr @g461, align 4
  ret void
}
define i32 @get461() {
  %v = load i32, ptr @g461, align 4
  ret i32 %v
}
define void @set462(i32 %v) {
  store i32 %v, ptr @g462, align 4
  ret void
}
define i32 @get462() {
  %v = load i32, ptr @g462, align 4
  ret i32 %v
}
define void @set463(i32 %v) {
  store i32 %v, ptr @g463, align 4
  ret void
}
define i32 @get463() {
  %v = load i32, ptr @g463, align 4
  ret i32 %v
}
define void @set464(i32 %v) {
  store i32 %v, ptr @g464, align 4
  ret void
}
define i32 @get464() {
  %v = load i32, ptr @g464, align 4
  ret i32 %v
}
define void @set465(i32 %v) {
  store i32 %v, ptr @g465, align 4
  ret void
}
define i32 @get465() {
  %v = load i32, ptr @g465, align 4
  ret i32 %v
}
define void @set466(i32 %v) {
  store i32 %v, ptr @g466, align 4
  ret void
}
define i32 @get466() {
  %v = load i32, ptr @g466, align 4
  ret i32 %v
}
define void @set467(i32 %v) {
  store i32 %v, ptr @g467, align 4
  ret void
}
define i32 @get467() {
  %v = load i32, ptr @g467, align 4
  ret i32 %v
}
define void @set468(i32 %v) {
  store i32 %v, ptr @g468, align 4
  ret void
}
define i32 @get468() {
  %v = load i32, ptr @g468, align 4
  ret i32 %v
}
define void @set469(i32 %v) {
  store i32 %v, ptr @g469, align 4
  ret void
}
define i32 @get469() {
  %v = load i32, ptr @g469, align 4
  ret i32 %v
}
define void @set470(i32 %v) {
  store i32 %v, ptr @g470, align 4
  ret void
}
define i32 @get470() {
  %v = load i32, ptr @g470, align 4
  ret i32 %v
}
define void @set471(i32 %v) {
  store i32 %v, ptr @g471, align 4
  ret void
}
define i32 @get471() {
  %v = load i32, ptr @g471, align 4
  ret i32 %v
}
define void @set472(i32 %v) {
  store i32 %v, ptr @g472, align 4
  ret void
}
define i32 @get472() {
  %v = load i32, ptr @g472, align 4
  ret i32 %v
}
define void @set473(i32 %v) {
  store i32 %v, ptr @g473, align 4
  ret void
}
define i32 @get473() {
  %v = load i32, ptr @g473, align 4
  ret i32 %v
}
define void @set474(i32 %v) {
  store i32 %v, ptr @g474, align 4
  ret void
}
define i32 @get474() {
  %v = load i32, ptr @g474, align 4
  ret i32 %v
}
define void @set475(i32 %v) {
  store i32 %v, ptr @g475, align 4
  ret void
}
define i32 @get475() {
  %v = load i32, ptr @g475, align 4
  ret i32 %v
}
define void @set476(i32 %v) {
  store i32 %v, ptr @g476, align 4
  ret void
}
define i32 @get476() {
  %v = load i32, ptr @g476, align 4
  ret i32 %v
}
define void @set477(i32 %v) {
  store i32 %v, ptr @g477, align 4
  ret void
}
define i32 @get477() {
  %v = load i32, ptr @g477, align 4
  ret i32 %v
}
define void @set478(i32 %v) {
  store i32 %v, ptr @g478, align 4
  ret void
}
define i32 @get478() {
  %v = load i32, ptr @g478, align 4
  ret i32 %v
}
define void @set479(i32 %v) {
  store i32 %v, ptr @g479, align 4
  ret void
}
define i32 @get479() {
  %v = load i32, ptr @g479, align 4
  ret i32 %v
}
define void @set480(i32 %v) {
  store i32 %v, ptr @g480, align 4
  ret void
}
define i32 @get480() {
  %v = load i32, ptr @g480, align 4
  ret i32 %v
}
define void @set481(i32 %v) {
  store i32 %v, ptr @g481, align 4
  ret void
}
define i32 @get481() {
  %v = load i32, ptr @g481, align 4
  ret i32 %v
}
define void @set482(i32 %v) {
  store i32 %v, ptr @g482, align 4
  ret void
}
define i32 @get482() {
  %v = load i32, ptr @g482, align 4
  ret i32 %v
}
define void @set483(i32 %v) {
  store i32 %v, ptr @g483, align 4
  ret void
}
define i32 @get483() {
  %v = load i32, ptr @g483, align 4
  ret i32 %v
}
define void @set484(i32 %v) {
  store i32 %v, ptr @g484, align 4
  ret void
}
define i32 @get484() {
  %v = load i32, ptr @g484, align 4
  ret i32 %v
}
define void @set485(i32 %v) {
  store i32 %v, ptr @g485, align 4
  ret void
}
define i32 @get485() {
  %v = load i32, ptr @g485, align 4
  ret i32 %v
}
define void @set486(i32 %v) {
  store i32 %v, ptr @g486, align 4
  ret void
}
define i32 @get486() {
  %v = load i32, ptr @g486, align 4
  ret i32 %v
}
define void @set487(i32 %v) {
  store i32 %v, ptr @g487, align 4
  ret void
}
define i32 @get487() {
  %v = load i32, ptr @g487, align 4
  ret i32 %v
}
define void @set488(i32 %v) {
  store i32 %v, ptr @g488, align 4
  ret void
}
define i32 @get488() {
  %v = load i32, ptr @g488, align 4
  ret i32 %v
}
define void @set489(i32 %v) {
  store i32 %v, ptr @g489, align 4
  ret void
}
define i32 @get489() {
  %v = load i32, ptr @g489, align 4
  ret i32 %v
}
define void @set490(i32 %v) {
  store i32 %v, ptr @g490, align 4
  ret void
}
define i32 @get490() {
  %v = load i32, ptr @g490, align 4
  ret i32 %v
}
define void @set491(i32 %v) {
  store i32 %v, ptr @g491, align 4
  ret void
}
define i32 @get491() {
  %v = load i32, ptr @g491, align 4
  ret i32 %v
}
define void @set492(i32 %v) {
  store i32 %v, ptr @g492, align 4
  ret void
}
define i32 @get492() {
  %v = load i32, ptr @g492, align 4
  ret i32 %v
}
define void @set493(i32 %v) {
  store i32 %v, ptr @g493, align 4
  ret void
}
define i32 @get493() {
  %v = load i32, ptr @g493, align 4
  ret i32 %v
}
define void @set494(i32 %v) {
  store i32 %v, ptr @g494, align 4
  ret void
}
define i32 @get494() {
  %v = load i32, ptr @g494, align 4
  ret i32 %v
}
define void @set495(i32 %v) {
  store i32 %v, ptr @g495, align 4
  ret void
}
define i32 @get495() {
  %v = load i32, ptr @g495, align 4
  ret i32 %v
}
define void @set496(i32 %v) {
  store i32 %v, ptr @g496, align 4
  ret void
}
define i32 @get496() {
  %v = load i32, ptr @g496, align 4
  ret i32 %v
}
define void @set497(i32 %v) {
  store i32 %v, ptr @g497, align 4
  ret void
}
define i32 @get497() {
  %v = load i32, ptr @g497, align 4
  ret i32 %v
}
define void @set498(i32 %v) {
  store i32 %v, ptr @g498, align 4
  ret void
}
define i32 @get498() {
  %v = load i32, ptr @g498, align 4
  ret i32 %v
}
define void @set499(i32 %v) {
  store i32 %v, ptr @g499, align 4
  ret void
}
define i32 @get499() {
  %v = load i32, ptr @g499, align 4
  ret i32 %v
}

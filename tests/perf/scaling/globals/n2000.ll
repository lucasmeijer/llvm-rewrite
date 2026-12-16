; @perf-size: 2000
; @opt: -passes=globalopt
; @opt: -O2
; @perf: opt
; @perf: opt -passes=globalopt
; @perf: opt -O2
; @perf: llc -O0 -mtriple=x86_64-unknown-linux-gnu
; @perf: llc -O2 -mtriple=x86_64-unknown-linux-gnu
; @generated: harness/run gen-perf, shape 'globals', n=2000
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
@g500 = internal global i32 500, align 4
@g501 = internal global i32 501, align 4
@g502 = internal global i32 502, align 4
@g503 = internal global i32 503, align 4
@g504 = internal global i32 504, align 4
@g505 = internal global i32 505, align 4
@g506 = internal global i32 506, align 4
@g507 = internal global i32 507, align 4
@g508 = internal global i32 508, align 4
@g509 = internal global i32 509, align 4
@g510 = internal global i32 510, align 4
@g511 = internal global i32 511, align 4
@g512 = internal global i32 512, align 4
@g513 = internal global i32 513, align 4
@g514 = internal global i32 514, align 4
@g515 = internal global i32 515, align 4
@g516 = internal global i32 516, align 4
@g517 = internal global i32 517, align 4
@g518 = internal global i32 518, align 4
@g519 = internal global i32 519, align 4
@g520 = internal global i32 520, align 4
@g521 = internal global i32 521, align 4
@g522 = internal global i32 522, align 4
@g523 = internal global i32 523, align 4
@g524 = internal global i32 524, align 4
@g525 = internal global i32 525, align 4
@g526 = internal global i32 526, align 4
@g527 = internal global i32 527, align 4
@g528 = internal global i32 528, align 4
@g529 = internal global i32 529, align 4
@g530 = internal global i32 530, align 4
@g531 = internal global i32 531, align 4
@g532 = internal global i32 532, align 4
@g533 = internal global i32 533, align 4
@g534 = internal global i32 534, align 4
@g535 = internal global i32 535, align 4
@g536 = internal global i32 536, align 4
@g537 = internal global i32 537, align 4
@g538 = internal global i32 538, align 4
@g539 = internal global i32 539, align 4
@g540 = internal global i32 540, align 4
@g541 = internal global i32 541, align 4
@g542 = internal global i32 542, align 4
@g543 = internal global i32 543, align 4
@g544 = internal global i32 544, align 4
@g545 = internal global i32 545, align 4
@g546 = internal global i32 546, align 4
@g547 = internal global i32 547, align 4
@g548 = internal global i32 548, align 4
@g549 = internal global i32 549, align 4
@g550 = internal global i32 550, align 4
@g551 = internal global i32 551, align 4
@g552 = internal global i32 552, align 4
@g553 = internal global i32 553, align 4
@g554 = internal global i32 554, align 4
@g555 = internal global i32 555, align 4
@g556 = internal global i32 556, align 4
@g557 = internal global i32 557, align 4
@g558 = internal global i32 558, align 4
@g559 = internal global i32 559, align 4
@g560 = internal global i32 560, align 4
@g561 = internal global i32 561, align 4
@g562 = internal global i32 562, align 4
@g563 = internal global i32 563, align 4
@g564 = internal global i32 564, align 4
@g565 = internal global i32 565, align 4
@g566 = internal global i32 566, align 4
@g567 = internal global i32 567, align 4
@g568 = internal global i32 568, align 4
@g569 = internal global i32 569, align 4
@g570 = internal global i32 570, align 4
@g571 = internal global i32 571, align 4
@g572 = internal global i32 572, align 4
@g573 = internal global i32 573, align 4
@g574 = internal global i32 574, align 4
@g575 = internal global i32 575, align 4
@g576 = internal global i32 576, align 4
@g577 = internal global i32 577, align 4
@g578 = internal global i32 578, align 4
@g579 = internal global i32 579, align 4
@g580 = internal global i32 580, align 4
@g581 = internal global i32 581, align 4
@g582 = internal global i32 582, align 4
@g583 = internal global i32 583, align 4
@g584 = internal global i32 584, align 4
@g585 = internal global i32 585, align 4
@g586 = internal global i32 586, align 4
@g587 = internal global i32 587, align 4
@g588 = internal global i32 588, align 4
@g589 = internal global i32 589, align 4
@g590 = internal global i32 590, align 4
@g591 = internal global i32 591, align 4
@g592 = internal global i32 592, align 4
@g593 = internal global i32 593, align 4
@g594 = internal global i32 594, align 4
@g595 = internal global i32 595, align 4
@g596 = internal global i32 596, align 4
@g597 = internal global i32 597, align 4
@g598 = internal global i32 598, align 4
@g599 = internal global i32 599, align 4
@g600 = internal global i32 600, align 4
@g601 = internal global i32 601, align 4
@g602 = internal global i32 602, align 4
@g603 = internal global i32 603, align 4
@g604 = internal global i32 604, align 4
@g605 = internal global i32 605, align 4
@g606 = internal global i32 606, align 4
@g607 = internal global i32 607, align 4
@g608 = internal global i32 608, align 4
@g609 = internal global i32 609, align 4
@g610 = internal global i32 610, align 4
@g611 = internal global i32 611, align 4
@g612 = internal global i32 612, align 4
@g613 = internal global i32 613, align 4
@g614 = internal global i32 614, align 4
@g615 = internal global i32 615, align 4
@g616 = internal global i32 616, align 4
@g617 = internal global i32 617, align 4
@g618 = internal global i32 618, align 4
@g619 = internal global i32 619, align 4
@g620 = internal global i32 620, align 4
@g621 = internal global i32 621, align 4
@g622 = internal global i32 622, align 4
@g623 = internal global i32 623, align 4
@g624 = internal global i32 624, align 4
@g625 = internal global i32 625, align 4
@g626 = internal global i32 626, align 4
@g627 = internal global i32 627, align 4
@g628 = internal global i32 628, align 4
@g629 = internal global i32 629, align 4
@g630 = internal global i32 630, align 4
@g631 = internal global i32 631, align 4
@g632 = internal global i32 632, align 4
@g633 = internal global i32 633, align 4
@g634 = internal global i32 634, align 4
@g635 = internal global i32 635, align 4
@g636 = internal global i32 636, align 4
@g637 = internal global i32 637, align 4
@g638 = internal global i32 638, align 4
@g639 = internal global i32 639, align 4
@g640 = internal global i32 640, align 4
@g641 = internal global i32 641, align 4
@g642 = internal global i32 642, align 4
@g643 = internal global i32 643, align 4
@g644 = internal global i32 644, align 4
@g645 = internal global i32 645, align 4
@g646 = internal global i32 646, align 4
@g647 = internal global i32 647, align 4
@g648 = internal global i32 648, align 4
@g649 = internal global i32 649, align 4
@g650 = internal global i32 650, align 4
@g651 = internal global i32 651, align 4
@g652 = internal global i32 652, align 4
@g653 = internal global i32 653, align 4
@g654 = internal global i32 654, align 4
@g655 = internal global i32 655, align 4
@g656 = internal global i32 656, align 4
@g657 = internal global i32 657, align 4
@g658 = internal global i32 658, align 4
@g659 = internal global i32 659, align 4
@g660 = internal global i32 660, align 4
@g661 = internal global i32 661, align 4
@g662 = internal global i32 662, align 4
@g663 = internal global i32 663, align 4
@g664 = internal global i32 664, align 4
@g665 = internal global i32 665, align 4
@g666 = internal global i32 666, align 4
@g667 = internal global i32 667, align 4
@g668 = internal global i32 668, align 4
@g669 = internal global i32 669, align 4
@g670 = internal global i32 670, align 4
@g671 = internal global i32 671, align 4
@g672 = internal global i32 672, align 4
@g673 = internal global i32 673, align 4
@g674 = internal global i32 674, align 4
@g675 = internal global i32 675, align 4
@g676 = internal global i32 676, align 4
@g677 = internal global i32 677, align 4
@g678 = internal global i32 678, align 4
@g679 = internal global i32 679, align 4
@g680 = internal global i32 680, align 4
@g681 = internal global i32 681, align 4
@g682 = internal global i32 682, align 4
@g683 = internal global i32 683, align 4
@g684 = internal global i32 684, align 4
@g685 = internal global i32 685, align 4
@g686 = internal global i32 686, align 4
@g687 = internal global i32 687, align 4
@g688 = internal global i32 688, align 4
@g689 = internal global i32 689, align 4
@g690 = internal global i32 690, align 4
@g691 = internal global i32 691, align 4
@g692 = internal global i32 692, align 4
@g693 = internal global i32 693, align 4
@g694 = internal global i32 694, align 4
@g695 = internal global i32 695, align 4
@g696 = internal global i32 696, align 4
@g697 = internal global i32 697, align 4
@g698 = internal global i32 698, align 4
@g699 = internal global i32 699, align 4
@g700 = internal global i32 700, align 4
@g701 = internal global i32 701, align 4
@g702 = internal global i32 702, align 4
@g703 = internal global i32 703, align 4
@g704 = internal global i32 704, align 4
@g705 = internal global i32 705, align 4
@g706 = internal global i32 706, align 4
@g707 = internal global i32 707, align 4
@g708 = internal global i32 708, align 4
@g709 = internal global i32 709, align 4
@g710 = internal global i32 710, align 4
@g711 = internal global i32 711, align 4
@g712 = internal global i32 712, align 4
@g713 = internal global i32 713, align 4
@g714 = internal global i32 714, align 4
@g715 = internal global i32 715, align 4
@g716 = internal global i32 716, align 4
@g717 = internal global i32 717, align 4
@g718 = internal global i32 718, align 4
@g719 = internal global i32 719, align 4
@g720 = internal global i32 720, align 4
@g721 = internal global i32 721, align 4
@g722 = internal global i32 722, align 4
@g723 = internal global i32 723, align 4
@g724 = internal global i32 724, align 4
@g725 = internal global i32 725, align 4
@g726 = internal global i32 726, align 4
@g727 = internal global i32 727, align 4
@g728 = internal global i32 728, align 4
@g729 = internal global i32 729, align 4
@g730 = internal global i32 730, align 4
@g731 = internal global i32 731, align 4
@g732 = internal global i32 732, align 4
@g733 = internal global i32 733, align 4
@g734 = internal global i32 734, align 4
@g735 = internal global i32 735, align 4
@g736 = internal global i32 736, align 4
@g737 = internal global i32 737, align 4
@g738 = internal global i32 738, align 4
@g739 = internal global i32 739, align 4
@g740 = internal global i32 740, align 4
@g741 = internal global i32 741, align 4
@g742 = internal global i32 742, align 4
@g743 = internal global i32 743, align 4
@g744 = internal global i32 744, align 4
@g745 = internal global i32 745, align 4
@g746 = internal global i32 746, align 4
@g747 = internal global i32 747, align 4
@g748 = internal global i32 748, align 4
@g749 = internal global i32 749, align 4
@g750 = internal global i32 750, align 4
@g751 = internal global i32 751, align 4
@g752 = internal global i32 752, align 4
@g753 = internal global i32 753, align 4
@g754 = internal global i32 754, align 4
@g755 = internal global i32 755, align 4
@g756 = internal global i32 756, align 4
@g757 = internal global i32 757, align 4
@g758 = internal global i32 758, align 4
@g759 = internal global i32 759, align 4
@g760 = internal global i32 760, align 4
@g761 = internal global i32 761, align 4
@g762 = internal global i32 762, align 4
@g763 = internal global i32 763, align 4
@g764 = internal global i32 764, align 4
@g765 = internal global i32 765, align 4
@g766 = internal global i32 766, align 4
@g767 = internal global i32 767, align 4
@g768 = internal global i32 768, align 4
@g769 = internal global i32 769, align 4
@g770 = internal global i32 770, align 4
@g771 = internal global i32 771, align 4
@g772 = internal global i32 772, align 4
@g773 = internal global i32 773, align 4
@g774 = internal global i32 774, align 4
@g775 = internal global i32 775, align 4
@g776 = internal global i32 776, align 4
@g777 = internal global i32 777, align 4
@g778 = internal global i32 778, align 4
@g779 = internal global i32 779, align 4
@g780 = internal global i32 780, align 4
@g781 = internal global i32 781, align 4
@g782 = internal global i32 782, align 4
@g783 = internal global i32 783, align 4
@g784 = internal global i32 784, align 4
@g785 = internal global i32 785, align 4
@g786 = internal global i32 786, align 4
@g787 = internal global i32 787, align 4
@g788 = internal global i32 788, align 4
@g789 = internal global i32 789, align 4
@g790 = internal global i32 790, align 4
@g791 = internal global i32 791, align 4
@g792 = internal global i32 792, align 4
@g793 = internal global i32 793, align 4
@g794 = internal global i32 794, align 4
@g795 = internal global i32 795, align 4
@g796 = internal global i32 796, align 4
@g797 = internal global i32 797, align 4
@g798 = internal global i32 798, align 4
@g799 = internal global i32 799, align 4
@g800 = internal global i32 800, align 4
@g801 = internal global i32 801, align 4
@g802 = internal global i32 802, align 4
@g803 = internal global i32 803, align 4
@g804 = internal global i32 804, align 4
@g805 = internal global i32 805, align 4
@g806 = internal global i32 806, align 4
@g807 = internal global i32 807, align 4
@g808 = internal global i32 808, align 4
@g809 = internal global i32 809, align 4
@g810 = internal global i32 810, align 4
@g811 = internal global i32 811, align 4
@g812 = internal global i32 812, align 4
@g813 = internal global i32 813, align 4
@g814 = internal global i32 814, align 4
@g815 = internal global i32 815, align 4
@g816 = internal global i32 816, align 4
@g817 = internal global i32 817, align 4
@g818 = internal global i32 818, align 4
@g819 = internal global i32 819, align 4
@g820 = internal global i32 820, align 4
@g821 = internal global i32 821, align 4
@g822 = internal global i32 822, align 4
@g823 = internal global i32 823, align 4
@g824 = internal global i32 824, align 4
@g825 = internal global i32 825, align 4
@g826 = internal global i32 826, align 4
@g827 = internal global i32 827, align 4
@g828 = internal global i32 828, align 4
@g829 = internal global i32 829, align 4
@g830 = internal global i32 830, align 4
@g831 = internal global i32 831, align 4
@g832 = internal global i32 832, align 4
@g833 = internal global i32 833, align 4
@g834 = internal global i32 834, align 4
@g835 = internal global i32 835, align 4
@g836 = internal global i32 836, align 4
@g837 = internal global i32 837, align 4
@g838 = internal global i32 838, align 4
@g839 = internal global i32 839, align 4
@g840 = internal global i32 840, align 4
@g841 = internal global i32 841, align 4
@g842 = internal global i32 842, align 4
@g843 = internal global i32 843, align 4
@g844 = internal global i32 844, align 4
@g845 = internal global i32 845, align 4
@g846 = internal global i32 846, align 4
@g847 = internal global i32 847, align 4
@g848 = internal global i32 848, align 4
@g849 = internal global i32 849, align 4
@g850 = internal global i32 850, align 4
@g851 = internal global i32 851, align 4
@g852 = internal global i32 852, align 4
@g853 = internal global i32 853, align 4
@g854 = internal global i32 854, align 4
@g855 = internal global i32 855, align 4
@g856 = internal global i32 856, align 4
@g857 = internal global i32 857, align 4
@g858 = internal global i32 858, align 4
@g859 = internal global i32 859, align 4
@g860 = internal global i32 860, align 4
@g861 = internal global i32 861, align 4
@g862 = internal global i32 862, align 4
@g863 = internal global i32 863, align 4
@g864 = internal global i32 864, align 4
@g865 = internal global i32 865, align 4
@g866 = internal global i32 866, align 4
@g867 = internal global i32 867, align 4
@g868 = internal global i32 868, align 4
@g869 = internal global i32 869, align 4
@g870 = internal global i32 870, align 4
@g871 = internal global i32 871, align 4
@g872 = internal global i32 872, align 4
@g873 = internal global i32 873, align 4
@g874 = internal global i32 874, align 4
@g875 = internal global i32 875, align 4
@g876 = internal global i32 876, align 4
@g877 = internal global i32 877, align 4
@g878 = internal global i32 878, align 4
@g879 = internal global i32 879, align 4
@g880 = internal global i32 880, align 4
@g881 = internal global i32 881, align 4
@g882 = internal global i32 882, align 4
@g883 = internal global i32 883, align 4
@g884 = internal global i32 884, align 4
@g885 = internal global i32 885, align 4
@g886 = internal global i32 886, align 4
@g887 = internal global i32 887, align 4
@g888 = internal global i32 888, align 4
@g889 = internal global i32 889, align 4
@g890 = internal global i32 890, align 4
@g891 = internal global i32 891, align 4
@g892 = internal global i32 892, align 4
@g893 = internal global i32 893, align 4
@g894 = internal global i32 894, align 4
@g895 = internal global i32 895, align 4
@g896 = internal global i32 896, align 4
@g897 = internal global i32 897, align 4
@g898 = internal global i32 898, align 4
@g899 = internal global i32 899, align 4
@g900 = internal global i32 900, align 4
@g901 = internal global i32 901, align 4
@g902 = internal global i32 902, align 4
@g903 = internal global i32 903, align 4
@g904 = internal global i32 904, align 4
@g905 = internal global i32 905, align 4
@g906 = internal global i32 906, align 4
@g907 = internal global i32 907, align 4
@g908 = internal global i32 908, align 4
@g909 = internal global i32 909, align 4
@g910 = internal global i32 910, align 4
@g911 = internal global i32 911, align 4
@g912 = internal global i32 912, align 4
@g913 = internal global i32 913, align 4
@g914 = internal global i32 914, align 4
@g915 = internal global i32 915, align 4
@g916 = internal global i32 916, align 4
@g917 = internal global i32 917, align 4
@g918 = internal global i32 918, align 4
@g919 = internal global i32 919, align 4
@g920 = internal global i32 920, align 4
@g921 = internal global i32 921, align 4
@g922 = internal global i32 922, align 4
@g923 = internal global i32 923, align 4
@g924 = internal global i32 924, align 4
@g925 = internal global i32 925, align 4
@g926 = internal global i32 926, align 4
@g927 = internal global i32 927, align 4
@g928 = internal global i32 928, align 4
@g929 = internal global i32 929, align 4
@g930 = internal global i32 930, align 4
@g931 = internal global i32 931, align 4
@g932 = internal global i32 932, align 4
@g933 = internal global i32 933, align 4
@g934 = internal global i32 934, align 4
@g935 = internal global i32 935, align 4
@g936 = internal global i32 936, align 4
@g937 = internal global i32 937, align 4
@g938 = internal global i32 938, align 4
@g939 = internal global i32 939, align 4
@g940 = internal global i32 940, align 4
@g941 = internal global i32 941, align 4
@g942 = internal global i32 942, align 4
@g943 = internal global i32 943, align 4
@g944 = internal global i32 944, align 4
@g945 = internal global i32 945, align 4
@g946 = internal global i32 946, align 4
@g947 = internal global i32 947, align 4
@g948 = internal global i32 948, align 4
@g949 = internal global i32 949, align 4
@g950 = internal global i32 950, align 4
@g951 = internal global i32 951, align 4
@g952 = internal global i32 952, align 4
@g953 = internal global i32 953, align 4
@g954 = internal global i32 954, align 4
@g955 = internal global i32 955, align 4
@g956 = internal global i32 956, align 4
@g957 = internal global i32 957, align 4
@g958 = internal global i32 958, align 4
@g959 = internal global i32 959, align 4
@g960 = internal global i32 960, align 4
@g961 = internal global i32 961, align 4
@g962 = internal global i32 962, align 4
@g963 = internal global i32 963, align 4
@g964 = internal global i32 964, align 4
@g965 = internal global i32 965, align 4
@g966 = internal global i32 966, align 4
@g967 = internal global i32 967, align 4
@g968 = internal global i32 968, align 4
@g969 = internal global i32 969, align 4
@g970 = internal global i32 970, align 4
@g971 = internal global i32 971, align 4
@g972 = internal global i32 972, align 4
@g973 = internal global i32 973, align 4
@g974 = internal global i32 974, align 4
@g975 = internal global i32 975, align 4
@g976 = internal global i32 976, align 4
@g977 = internal global i32 977, align 4
@g978 = internal global i32 978, align 4
@g979 = internal global i32 979, align 4
@g980 = internal global i32 980, align 4
@g981 = internal global i32 981, align 4
@g982 = internal global i32 982, align 4
@g983 = internal global i32 983, align 4
@g984 = internal global i32 984, align 4
@g985 = internal global i32 985, align 4
@g986 = internal global i32 986, align 4
@g987 = internal global i32 987, align 4
@g988 = internal global i32 988, align 4
@g989 = internal global i32 989, align 4
@g990 = internal global i32 990, align 4
@g991 = internal global i32 991, align 4
@g992 = internal global i32 992, align 4
@g993 = internal global i32 993, align 4
@g994 = internal global i32 994, align 4
@g995 = internal global i32 995, align 4
@g996 = internal global i32 996, align 4
@g997 = internal global i32 997, align 4
@g998 = internal global i32 998, align 4
@g999 = internal global i32 999, align 4
@g1000 = internal global i32 1000, align 4
@g1001 = internal global i32 1001, align 4
@g1002 = internal global i32 1002, align 4
@g1003 = internal global i32 1003, align 4
@g1004 = internal global i32 1004, align 4
@g1005 = internal global i32 1005, align 4
@g1006 = internal global i32 1006, align 4
@g1007 = internal global i32 1007, align 4
@g1008 = internal global i32 1008, align 4
@g1009 = internal global i32 1009, align 4
@g1010 = internal global i32 1010, align 4
@g1011 = internal global i32 1011, align 4
@g1012 = internal global i32 1012, align 4
@g1013 = internal global i32 1013, align 4
@g1014 = internal global i32 1014, align 4
@g1015 = internal global i32 1015, align 4
@g1016 = internal global i32 1016, align 4
@g1017 = internal global i32 1017, align 4
@g1018 = internal global i32 1018, align 4
@g1019 = internal global i32 1019, align 4
@g1020 = internal global i32 1020, align 4
@g1021 = internal global i32 1021, align 4
@g1022 = internal global i32 1022, align 4
@g1023 = internal global i32 1023, align 4
@g1024 = internal global i32 1024, align 4
@g1025 = internal global i32 1025, align 4
@g1026 = internal global i32 1026, align 4
@g1027 = internal global i32 1027, align 4
@g1028 = internal global i32 1028, align 4
@g1029 = internal global i32 1029, align 4
@g1030 = internal global i32 1030, align 4
@g1031 = internal global i32 1031, align 4
@g1032 = internal global i32 1032, align 4
@g1033 = internal global i32 1033, align 4
@g1034 = internal global i32 1034, align 4
@g1035 = internal global i32 1035, align 4
@g1036 = internal global i32 1036, align 4
@g1037 = internal global i32 1037, align 4
@g1038 = internal global i32 1038, align 4
@g1039 = internal global i32 1039, align 4
@g1040 = internal global i32 1040, align 4
@g1041 = internal global i32 1041, align 4
@g1042 = internal global i32 1042, align 4
@g1043 = internal global i32 1043, align 4
@g1044 = internal global i32 1044, align 4
@g1045 = internal global i32 1045, align 4
@g1046 = internal global i32 1046, align 4
@g1047 = internal global i32 1047, align 4
@g1048 = internal global i32 1048, align 4
@g1049 = internal global i32 1049, align 4
@g1050 = internal global i32 1050, align 4
@g1051 = internal global i32 1051, align 4
@g1052 = internal global i32 1052, align 4
@g1053 = internal global i32 1053, align 4
@g1054 = internal global i32 1054, align 4
@g1055 = internal global i32 1055, align 4
@g1056 = internal global i32 1056, align 4
@g1057 = internal global i32 1057, align 4
@g1058 = internal global i32 1058, align 4
@g1059 = internal global i32 1059, align 4
@g1060 = internal global i32 1060, align 4
@g1061 = internal global i32 1061, align 4
@g1062 = internal global i32 1062, align 4
@g1063 = internal global i32 1063, align 4
@g1064 = internal global i32 1064, align 4
@g1065 = internal global i32 1065, align 4
@g1066 = internal global i32 1066, align 4
@g1067 = internal global i32 1067, align 4
@g1068 = internal global i32 1068, align 4
@g1069 = internal global i32 1069, align 4
@g1070 = internal global i32 1070, align 4
@g1071 = internal global i32 1071, align 4
@g1072 = internal global i32 1072, align 4
@g1073 = internal global i32 1073, align 4
@g1074 = internal global i32 1074, align 4
@g1075 = internal global i32 1075, align 4
@g1076 = internal global i32 1076, align 4
@g1077 = internal global i32 1077, align 4
@g1078 = internal global i32 1078, align 4
@g1079 = internal global i32 1079, align 4
@g1080 = internal global i32 1080, align 4
@g1081 = internal global i32 1081, align 4
@g1082 = internal global i32 1082, align 4
@g1083 = internal global i32 1083, align 4
@g1084 = internal global i32 1084, align 4
@g1085 = internal global i32 1085, align 4
@g1086 = internal global i32 1086, align 4
@g1087 = internal global i32 1087, align 4
@g1088 = internal global i32 1088, align 4
@g1089 = internal global i32 1089, align 4
@g1090 = internal global i32 1090, align 4
@g1091 = internal global i32 1091, align 4
@g1092 = internal global i32 1092, align 4
@g1093 = internal global i32 1093, align 4
@g1094 = internal global i32 1094, align 4
@g1095 = internal global i32 1095, align 4
@g1096 = internal global i32 1096, align 4
@g1097 = internal global i32 1097, align 4
@g1098 = internal global i32 1098, align 4
@g1099 = internal global i32 1099, align 4
@g1100 = internal global i32 1100, align 4
@g1101 = internal global i32 1101, align 4
@g1102 = internal global i32 1102, align 4
@g1103 = internal global i32 1103, align 4
@g1104 = internal global i32 1104, align 4
@g1105 = internal global i32 1105, align 4
@g1106 = internal global i32 1106, align 4
@g1107 = internal global i32 1107, align 4
@g1108 = internal global i32 1108, align 4
@g1109 = internal global i32 1109, align 4
@g1110 = internal global i32 1110, align 4
@g1111 = internal global i32 1111, align 4
@g1112 = internal global i32 1112, align 4
@g1113 = internal global i32 1113, align 4
@g1114 = internal global i32 1114, align 4
@g1115 = internal global i32 1115, align 4
@g1116 = internal global i32 1116, align 4
@g1117 = internal global i32 1117, align 4
@g1118 = internal global i32 1118, align 4
@g1119 = internal global i32 1119, align 4
@g1120 = internal global i32 1120, align 4
@g1121 = internal global i32 1121, align 4
@g1122 = internal global i32 1122, align 4
@g1123 = internal global i32 1123, align 4
@g1124 = internal global i32 1124, align 4
@g1125 = internal global i32 1125, align 4
@g1126 = internal global i32 1126, align 4
@g1127 = internal global i32 1127, align 4
@g1128 = internal global i32 1128, align 4
@g1129 = internal global i32 1129, align 4
@g1130 = internal global i32 1130, align 4
@g1131 = internal global i32 1131, align 4
@g1132 = internal global i32 1132, align 4
@g1133 = internal global i32 1133, align 4
@g1134 = internal global i32 1134, align 4
@g1135 = internal global i32 1135, align 4
@g1136 = internal global i32 1136, align 4
@g1137 = internal global i32 1137, align 4
@g1138 = internal global i32 1138, align 4
@g1139 = internal global i32 1139, align 4
@g1140 = internal global i32 1140, align 4
@g1141 = internal global i32 1141, align 4
@g1142 = internal global i32 1142, align 4
@g1143 = internal global i32 1143, align 4
@g1144 = internal global i32 1144, align 4
@g1145 = internal global i32 1145, align 4
@g1146 = internal global i32 1146, align 4
@g1147 = internal global i32 1147, align 4
@g1148 = internal global i32 1148, align 4
@g1149 = internal global i32 1149, align 4
@g1150 = internal global i32 1150, align 4
@g1151 = internal global i32 1151, align 4
@g1152 = internal global i32 1152, align 4
@g1153 = internal global i32 1153, align 4
@g1154 = internal global i32 1154, align 4
@g1155 = internal global i32 1155, align 4
@g1156 = internal global i32 1156, align 4
@g1157 = internal global i32 1157, align 4
@g1158 = internal global i32 1158, align 4
@g1159 = internal global i32 1159, align 4
@g1160 = internal global i32 1160, align 4
@g1161 = internal global i32 1161, align 4
@g1162 = internal global i32 1162, align 4
@g1163 = internal global i32 1163, align 4
@g1164 = internal global i32 1164, align 4
@g1165 = internal global i32 1165, align 4
@g1166 = internal global i32 1166, align 4
@g1167 = internal global i32 1167, align 4
@g1168 = internal global i32 1168, align 4
@g1169 = internal global i32 1169, align 4
@g1170 = internal global i32 1170, align 4
@g1171 = internal global i32 1171, align 4
@g1172 = internal global i32 1172, align 4
@g1173 = internal global i32 1173, align 4
@g1174 = internal global i32 1174, align 4
@g1175 = internal global i32 1175, align 4
@g1176 = internal global i32 1176, align 4
@g1177 = internal global i32 1177, align 4
@g1178 = internal global i32 1178, align 4
@g1179 = internal global i32 1179, align 4
@g1180 = internal global i32 1180, align 4
@g1181 = internal global i32 1181, align 4
@g1182 = internal global i32 1182, align 4
@g1183 = internal global i32 1183, align 4
@g1184 = internal global i32 1184, align 4
@g1185 = internal global i32 1185, align 4
@g1186 = internal global i32 1186, align 4
@g1187 = internal global i32 1187, align 4
@g1188 = internal global i32 1188, align 4
@g1189 = internal global i32 1189, align 4
@g1190 = internal global i32 1190, align 4
@g1191 = internal global i32 1191, align 4
@g1192 = internal global i32 1192, align 4
@g1193 = internal global i32 1193, align 4
@g1194 = internal global i32 1194, align 4
@g1195 = internal global i32 1195, align 4
@g1196 = internal global i32 1196, align 4
@g1197 = internal global i32 1197, align 4
@g1198 = internal global i32 1198, align 4
@g1199 = internal global i32 1199, align 4
@g1200 = internal global i32 1200, align 4
@g1201 = internal global i32 1201, align 4
@g1202 = internal global i32 1202, align 4
@g1203 = internal global i32 1203, align 4
@g1204 = internal global i32 1204, align 4
@g1205 = internal global i32 1205, align 4
@g1206 = internal global i32 1206, align 4
@g1207 = internal global i32 1207, align 4
@g1208 = internal global i32 1208, align 4
@g1209 = internal global i32 1209, align 4
@g1210 = internal global i32 1210, align 4
@g1211 = internal global i32 1211, align 4
@g1212 = internal global i32 1212, align 4
@g1213 = internal global i32 1213, align 4
@g1214 = internal global i32 1214, align 4
@g1215 = internal global i32 1215, align 4
@g1216 = internal global i32 1216, align 4
@g1217 = internal global i32 1217, align 4
@g1218 = internal global i32 1218, align 4
@g1219 = internal global i32 1219, align 4
@g1220 = internal global i32 1220, align 4
@g1221 = internal global i32 1221, align 4
@g1222 = internal global i32 1222, align 4
@g1223 = internal global i32 1223, align 4
@g1224 = internal global i32 1224, align 4
@g1225 = internal global i32 1225, align 4
@g1226 = internal global i32 1226, align 4
@g1227 = internal global i32 1227, align 4
@g1228 = internal global i32 1228, align 4
@g1229 = internal global i32 1229, align 4
@g1230 = internal global i32 1230, align 4
@g1231 = internal global i32 1231, align 4
@g1232 = internal global i32 1232, align 4
@g1233 = internal global i32 1233, align 4
@g1234 = internal global i32 1234, align 4
@g1235 = internal global i32 1235, align 4
@g1236 = internal global i32 1236, align 4
@g1237 = internal global i32 1237, align 4
@g1238 = internal global i32 1238, align 4
@g1239 = internal global i32 1239, align 4
@g1240 = internal global i32 1240, align 4
@g1241 = internal global i32 1241, align 4
@g1242 = internal global i32 1242, align 4
@g1243 = internal global i32 1243, align 4
@g1244 = internal global i32 1244, align 4
@g1245 = internal global i32 1245, align 4
@g1246 = internal global i32 1246, align 4
@g1247 = internal global i32 1247, align 4
@g1248 = internal global i32 1248, align 4
@g1249 = internal global i32 1249, align 4
@g1250 = internal global i32 1250, align 4
@g1251 = internal global i32 1251, align 4
@g1252 = internal global i32 1252, align 4
@g1253 = internal global i32 1253, align 4
@g1254 = internal global i32 1254, align 4
@g1255 = internal global i32 1255, align 4
@g1256 = internal global i32 1256, align 4
@g1257 = internal global i32 1257, align 4
@g1258 = internal global i32 1258, align 4
@g1259 = internal global i32 1259, align 4
@g1260 = internal global i32 1260, align 4
@g1261 = internal global i32 1261, align 4
@g1262 = internal global i32 1262, align 4
@g1263 = internal global i32 1263, align 4
@g1264 = internal global i32 1264, align 4
@g1265 = internal global i32 1265, align 4
@g1266 = internal global i32 1266, align 4
@g1267 = internal global i32 1267, align 4
@g1268 = internal global i32 1268, align 4
@g1269 = internal global i32 1269, align 4
@g1270 = internal global i32 1270, align 4
@g1271 = internal global i32 1271, align 4
@g1272 = internal global i32 1272, align 4
@g1273 = internal global i32 1273, align 4
@g1274 = internal global i32 1274, align 4
@g1275 = internal global i32 1275, align 4
@g1276 = internal global i32 1276, align 4
@g1277 = internal global i32 1277, align 4
@g1278 = internal global i32 1278, align 4
@g1279 = internal global i32 1279, align 4
@g1280 = internal global i32 1280, align 4
@g1281 = internal global i32 1281, align 4
@g1282 = internal global i32 1282, align 4
@g1283 = internal global i32 1283, align 4
@g1284 = internal global i32 1284, align 4
@g1285 = internal global i32 1285, align 4
@g1286 = internal global i32 1286, align 4
@g1287 = internal global i32 1287, align 4
@g1288 = internal global i32 1288, align 4
@g1289 = internal global i32 1289, align 4
@g1290 = internal global i32 1290, align 4
@g1291 = internal global i32 1291, align 4
@g1292 = internal global i32 1292, align 4
@g1293 = internal global i32 1293, align 4
@g1294 = internal global i32 1294, align 4
@g1295 = internal global i32 1295, align 4
@g1296 = internal global i32 1296, align 4
@g1297 = internal global i32 1297, align 4
@g1298 = internal global i32 1298, align 4
@g1299 = internal global i32 1299, align 4
@g1300 = internal global i32 1300, align 4
@g1301 = internal global i32 1301, align 4
@g1302 = internal global i32 1302, align 4
@g1303 = internal global i32 1303, align 4
@g1304 = internal global i32 1304, align 4
@g1305 = internal global i32 1305, align 4
@g1306 = internal global i32 1306, align 4
@g1307 = internal global i32 1307, align 4
@g1308 = internal global i32 1308, align 4
@g1309 = internal global i32 1309, align 4
@g1310 = internal global i32 1310, align 4
@g1311 = internal global i32 1311, align 4
@g1312 = internal global i32 1312, align 4
@g1313 = internal global i32 1313, align 4
@g1314 = internal global i32 1314, align 4
@g1315 = internal global i32 1315, align 4
@g1316 = internal global i32 1316, align 4
@g1317 = internal global i32 1317, align 4
@g1318 = internal global i32 1318, align 4
@g1319 = internal global i32 1319, align 4
@g1320 = internal global i32 1320, align 4
@g1321 = internal global i32 1321, align 4
@g1322 = internal global i32 1322, align 4
@g1323 = internal global i32 1323, align 4
@g1324 = internal global i32 1324, align 4
@g1325 = internal global i32 1325, align 4
@g1326 = internal global i32 1326, align 4
@g1327 = internal global i32 1327, align 4
@g1328 = internal global i32 1328, align 4
@g1329 = internal global i32 1329, align 4
@g1330 = internal global i32 1330, align 4
@g1331 = internal global i32 1331, align 4
@g1332 = internal global i32 1332, align 4
@g1333 = internal global i32 1333, align 4
@g1334 = internal global i32 1334, align 4
@g1335 = internal global i32 1335, align 4
@g1336 = internal global i32 1336, align 4
@g1337 = internal global i32 1337, align 4
@g1338 = internal global i32 1338, align 4
@g1339 = internal global i32 1339, align 4
@g1340 = internal global i32 1340, align 4
@g1341 = internal global i32 1341, align 4
@g1342 = internal global i32 1342, align 4
@g1343 = internal global i32 1343, align 4
@g1344 = internal global i32 1344, align 4
@g1345 = internal global i32 1345, align 4
@g1346 = internal global i32 1346, align 4
@g1347 = internal global i32 1347, align 4
@g1348 = internal global i32 1348, align 4
@g1349 = internal global i32 1349, align 4
@g1350 = internal global i32 1350, align 4
@g1351 = internal global i32 1351, align 4
@g1352 = internal global i32 1352, align 4
@g1353 = internal global i32 1353, align 4
@g1354 = internal global i32 1354, align 4
@g1355 = internal global i32 1355, align 4
@g1356 = internal global i32 1356, align 4
@g1357 = internal global i32 1357, align 4
@g1358 = internal global i32 1358, align 4
@g1359 = internal global i32 1359, align 4
@g1360 = internal global i32 1360, align 4
@g1361 = internal global i32 1361, align 4
@g1362 = internal global i32 1362, align 4
@g1363 = internal global i32 1363, align 4
@g1364 = internal global i32 1364, align 4
@g1365 = internal global i32 1365, align 4
@g1366 = internal global i32 1366, align 4
@g1367 = internal global i32 1367, align 4
@g1368 = internal global i32 1368, align 4
@g1369 = internal global i32 1369, align 4
@g1370 = internal global i32 1370, align 4
@g1371 = internal global i32 1371, align 4
@g1372 = internal global i32 1372, align 4
@g1373 = internal global i32 1373, align 4
@g1374 = internal global i32 1374, align 4
@g1375 = internal global i32 1375, align 4
@g1376 = internal global i32 1376, align 4
@g1377 = internal global i32 1377, align 4
@g1378 = internal global i32 1378, align 4
@g1379 = internal global i32 1379, align 4
@g1380 = internal global i32 1380, align 4
@g1381 = internal global i32 1381, align 4
@g1382 = internal global i32 1382, align 4
@g1383 = internal global i32 1383, align 4
@g1384 = internal global i32 1384, align 4
@g1385 = internal global i32 1385, align 4
@g1386 = internal global i32 1386, align 4
@g1387 = internal global i32 1387, align 4
@g1388 = internal global i32 1388, align 4
@g1389 = internal global i32 1389, align 4
@g1390 = internal global i32 1390, align 4
@g1391 = internal global i32 1391, align 4
@g1392 = internal global i32 1392, align 4
@g1393 = internal global i32 1393, align 4
@g1394 = internal global i32 1394, align 4
@g1395 = internal global i32 1395, align 4
@g1396 = internal global i32 1396, align 4
@g1397 = internal global i32 1397, align 4
@g1398 = internal global i32 1398, align 4
@g1399 = internal global i32 1399, align 4
@g1400 = internal global i32 1400, align 4
@g1401 = internal global i32 1401, align 4
@g1402 = internal global i32 1402, align 4
@g1403 = internal global i32 1403, align 4
@g1404 = internal global i32 1404, align 4
@g1405 = internal global i32 1405, align 4
@g1406 = internal global i32 1406, align 4
@g1407 = internal global i32 1407, align 4
@g1408 = internal global i32 1408, align 4
@g1409 = internal global i32 1409, align 4
@g1410 = internal global i32 1410, align 4
@g1411 = internal global i32 1411, align 4
@g1412 = internal global i32 1412, align 4
@g1413 = internal global i32 1413, align 4
@g1414 = internal global i32 1414, align 4
@g1415 = internal global i32 1415, align 4
@g1416 = internal global i32 1416, align 4
@g1417 = internal global i32 1417, align 4
@g1418 = internal global i32 1418, align 4
@g1419 = internal global i32 1419, align 4
@g1420 = internal global i32 1420, align 4
@g1421 = internal global i32 1421, align 4
@g1422 = internal global i32 1422, align 4
@g1423 = internal global i32 1423, align 4
@g1424 = internal global i32 1424, align 4
@g1425 = internal global i32 1425, align 4
@g1426 = internal global i32 1426, align 4
@g1427 = internal global i32 1427, align 4
@g1428 = internal global i32 1428, align 4
@g1429 = internal global i32 1429, align 4
@g1430 = internal global i32 1430, align 4
@g1431 = internal global i32 1431, align 4
@g1432 = internal global i32 1432, align 4
@g1433 = internal global i32 1433, align 4
@g1434 = internal global i32 1434, align 4
@g1435 = internal global i32 1435, align 4
@g1436 = internal global i32 1436, align 4
@g1437 = internal global i32 1437, align 4
@g1438 = internal global i32 1438, align 4
@g1439 = internal global i32 1439, align 4
@g1440 = internal global i32 1440, align 4
@g1441 = internal global i32 1441, align 4
@g1442 = internal global i32 1442, align 4
@g1443 = internal global i32 1443, align 4
@g1444 = internal global i32 1444, align 4
@g1445 = internal global i32 1445, align 4
@g1446 = internal global i32 1446, align 4
@g1447 = internal global i32 1447, align 4
@g1448 = internal global i32 1448, align 4
@g1449 = internal global i32 1449, align 4
@g1450 = internal global i32 1450, align 4
@g1451 = internal global i32 1451, align 4
@g1452 = internal global i32 1452, align 4
@g1453 = internal global i32 1453, align 4
@g1454 = internal global i32 1454, align 4
@g1455 = internal global i32 1455, align 4
@g1456 = internal global i32 1456, align 4
@g1457 = internal global i32 1457, align 4
@g1458 = internal global i32 1458, align 4
@g1459 = internal global i32 1459, align 4
@g1460 = internal global i32 1460, align 4
@g1461 = internal global i32 1461, align 4
@g1462 = internal global i32 1462, align 4
@g1463 = internal global i32 1463, align 4
@g1464 = internal global i32 1464, align 4
@g1465 = internal global i32 1465, align 4
@g1466 = internal global i32 1466, align 4
@g1467 = internal global i32 1467, align 4
@g1468 = internal global i32 1468, align 4
@g1469 = internal global i32 1469, align 4
@g1470 = internal global i32 1470, align 4
@g1471 = internal global i32 1471, align 4
@g1472 = internal global i32 1472, align 4
@g1473 = internal global i32 1473, align 4
@g1474 = internal global i32 1474, align 4
@g1475 = internal global i32 1475, align 4
@g1476 = internal global i32 1476, align 4
@g1477 = internal global i32 1477, align 4
@g1478 = internal global i32 1478, align 4
@g1479 = internal global i32 1479, align 4
@g1480 = internal global i32 1480, align 4
@g1481 = internal global i32 1481, align 4
@g1482 = internal global i32 1482, align 4
@g1483 = internal global i32 1483, align 4
@g1484 = internal global i32 1484, align 4
@g1485 = internal global i32 1485, align 4
@g1486 = internal global i32 1486, align 4
@g1487 = internal global i32 1487, align 4
@g1488 = internal global i32 1488, align 4
@g1489 = internal global i32 1489, align 4
@g1490 = internal global i32 1490, align 4
@g1491 = internal global i32 1491, align 4
@g1492 = internal global i32 1492, align 4
@g1493 = internal global i32 1493, align 4
@g1494 = internal global i32 1494, align 4
@g1495 = internal global i32 1495, align 4
@g1496 = internal global i32 1496, align 4
@g1497 = internal global i32 1497, align 4
@g1498 = internal global i32 1498, align 4
@g1499 = internal global i32 1499, align 4
@g1500 = internal global i32 1500, align 4
@g1501 = internal global i32 1501, align 4
@g1502 = internal global i32 1502, align 4
@g1503 = internal global i32 1503, align 4
@g1504 = internal global i32 1504, align 4
@g1505 = internal global i32 1505, align 4
@g1506 = internal global i32 1506, align 4
@g1507 = internal global i32 1507, align 4
@g1508 = internal global i32 1508, align 4
@g1509 = internal global i32 1509, align 4
@g1510 = internal global i32 1510, align 4
@g1511 = internal global i32 1511, align 4
@g1512 = internal global i32 1512, align 4
@g1513 = internal global i32 1513, align 4
@g1514 = internal global i32 1514, align 4
@g1515 = internal global i32 1515, align 4
@g1516 = internal global i32 1516, align 4
@g1517 = internal global i32 1517, align 4
@g1518 = internal global i32 1518, align 4
@g1519 = internal global i32 1519, align 4
@g1520 = internal global i32 1520, align 4
@g1521 = internal global i32 1521, align 4
@g1522 = internal global i32 1522, align 4
@g1523 = internal global i32 1523, align 4
@g1524 = internal global i32 1524, align 4
@g1525 = internal global i32 1525, align 4
@g1526 = internal global i32 1526, align 4
@g1527 = internal global i32 1527, align 4
@g1528 = internal global i32 1528, align 4
@g1529 = internal global i32 1529, align 4
@g1530 = internal global i32 1530, align 4
@g1531 = internal global i32 1531, align 4
@g1532 = internal global i32 1532, align 4
@g1533 = internal global i32 1533, align 4
@g1534 = internal global i32 1534, align 4
@g1535 = internal global i32 1535, align 4
@g1536 = internal global i32 1536, align 4
@g1537 = internal global i32 1537, align 4
@g1538 = internal global i32 1538, align 4
@g1539 = internal global i32 1539, align 4
@g1540 = internal global i32 1540, align 4
@g1541 = internal global i32 1541, align 4
@g1542 = internal global i32 1542, align 4
@g1543 = internal global i32 1543, align 4
@g1544 = internal global i32 1544, align 4
@g1545 = internal global i32 1545, align 4
@g1546 = internal global i32 1546, align 4
@g1547 = internal global i32 1547, align 4
@g1548 = internal global i32 1548, align 4
@g1549 = internal global i32 1549, align 4
@g1550 = internal global i32 1550, align 4
@g1551 = internal global i32 1551, align 4
@g1552 = internal global i32 1552, align 4
@g1553 = internal global i32 1553, align 4
@g1554 = internal global i32 1554, align 4
@g1555 = internal global i32 1555, align 4
@g1556 = internal global i32 1556, align 4
@g1557 = internal global i32 1557, align 4
@g1558 = internal global i32 1558, align 4
@g1559 = internal global i32 1559, align 4
@g1560 = internal global i32 1560, align 4
@g1561 = internal global i32 1561, align 4
@g1562 = internal global i32 1562, align 4
@g1563 = internal global i32 1563, align 4
@g1564 = internal global i32 1564, align 4
@g1565 = internal global i32 1565, align 4
@g1566 = internal global i32 1566, align 4
@g1567 = internal global i32 1567, align 4
@g1568 = internal global i32 1568, align 4
@g1569 = internal global i32 1569, align 4
@g1570 = internal global i32 1570, align 4
@g1571 = internal global i32 1571, align 4
@g1572 = internal global i32 1572, align 4
@g1573 = internal global i32 1573, align 4
@g1574 = internal global i32 1574, align 4
@g1575 = internal global i32 1575, align 4
@g1576 = internal global i32 1576, align 4
@g1577 = internal global i32 1577, align 4
@g1578 = internal global i32 1578, align 4
@g1579 = internal global i32 1579, align 4
@g1580 = internal global i32 1580, align 4
@g1581 = internal global i32 1581, align 4
@g1582 = internal global i32 1582, align 4
@g1583 = internal global i32 1583, align 4
@g1584 = internal global i32 1584, align 4
@g1585 = internal global i32 1585, align 4
@g1586 = internal global i32 1586, align 4
@g1587 = internal global i32 1587, align 4
@g1588 = internal global i32 1588, align 4
@g1589 = internal global i32 1589, align 4
@g1590 = internal global i32 1590, align 4
@g1591 = internal global i32 1591, align 4
@g1592 = internal global i32 1592, align 4
@g1593 = internal global i32 1593, align 4
@g1594 = internal global i32 1594, align 4
@g1595 = internal global i32 1595, align 4
@g1596 = internal global i32 1596, align 4
@g1597 = internal global i32 1597, align 4
@g1598 = internal global i32 1598, align 4
@g1599 = internal global i32 1599, align 4
@g1600 = internal global i32 1600, align 4
@g1601 = internal global i32 1601, align 4
@g1602 = internal global i32 1602, align 4
@g1603 = internal global i32 1603, align 4
@g1604 = internal global i32 1604, align 4
@g1605 = internal global i32 1605, align 4
@g1606 = internal global i32 1606, align 4
@g1607 = internal global i32 1607, align 4
@g1608 = internal global i32 1608, align 4
@g1609 = internal global i32 1609, align 4
@g1610 = internal global i32 1610, align 4
@g1611 = internal global i32 1611, align 4
@g1612 = internal global i32 1612, align 4
@g1613 = internal global i32 1613, align 4
@g1614 = internal global i32 1614, align 4
@g1615 = internal global i32 1615, align 4
@g1616 = internal global i32 1616, align 4
@g1617 = internal global i32 1617, align 4
@g1618 = internal global i32 1618, align 4
@g1619 = internal global i32 1619, align 4
@g1620 = internal global i32 1620, align 4
@g1621 = internal global i32 1621, align 4
@g1622 = internal global i32 1622, align 4
@g1623 = internal global i32 1623, align 4
@g1624 = internal global i32 1624, align 4
@g1625 = internal global i32 1625, align 4
@g1626 = internal global i32 1626, align 4
@g1627 = internal global i32 1627, align 4
@g1628 = internal global i32 1628, align 4
@g1629 = internal global i32 1629, align 4
@g1630 = internal global i32 1630, align 4
@g1631 = internal global i32 1631, align 4
@g1632 = internal global i32 1632, align 4
@g1633 = internal global i32 1633, align 4
@g1634 = internal global i32 1634, align 4
@g1635 = internal global i32 1635, align 4
@g1636 = internal global i32 1636, align 4
@g1637 = internal global i32 1637, align 4
@g1638 = internal global i32 1638, align 4
@g1639 = internal global i32 1639, align 4
@g1640 = internal global i32 1640, align 4
@g1641 = internal global i32 1641, align 4
@g1642 = internal global i32 1642, align 4
@g1643 = internal global i32 1643, align 4
@g1644 = internal global i32 1644, align 4
@g1645 = internal global i32 1645, align 4
@g1646 = internal global i32 1646, align 4
@g1647 = internal global i32 1647, align 4
@g1648 = internal global i32 1648, align 4
@g1649 = internal global i32 1649, align 4
@g1650 = internal global i32 1650, align 4
@g1651 = internal global i32 1651, align 4
@g1652 = internal global i32 1652, align 4
@g1653 = internal global i32 1653, align 4
@g1654 = internal global i32 1654, align 4
@g1655 = internal global i32 1655, align 4
@g1656 = internal global i32 1656, align 4
@g1657 = internal global i32 1657, align 4
@g1658 = internal global i32 1658, align 4
@g1659 = internal global i32 1659, align 4
@g1660 = internal global i32 1660, align 4
@g1661 = internal global i32 1661, align 4
@g1662 = internal global i32 1662, align 4
@g1663 = internal global i32 1663, align 4
@g1664 = internal global i32 1664, align 4
@g1665 = internal global i32 1665, align 4
@g1666 = internal global i32 1666, align 4
@g1667 = internal global i32 1667, align 4
@g1668 = internal global i32 1668, align 4
@g1669 = internal global i32 1669, align 4
@g1670 = internal global i32 1670, align 4
@g1671 = internal global i32 1671, align 4
@g1672 = internal global i32 1672, align 4
@g1673 = internal global i32 1673, align 4
@g1674 = internal global i32 1674, align 4
@g1675 = internal global i32 1675, align 4
@g1676 = internal global i32 1676, align 4
@g1677 = internal global i32 1677, align 4
@g1678 = internal global i32 1678, align 4
@g1679 = internal global i32 1679, align 4
@g1680 = internal global i32 1680, align 4
@g1681 = internal global i32 1681, align 4
@g1682 = internal global i32 1682, align 4
@g1683 = internal global i32 1683, align 4
@g1684 = internal global i32 1684, align 4
@g1685 = internal global i32 1685, align 4
@g1686 = internal global i32 1686, align 4
@g1687 = internal global i32 1687, align 4
@g1688 = internal global i32 1688, align 4
@g1689 = internal global i32 1689, align 4
@g1690 = internal global i32 1690, align 4
@g1691 = internal global i32 1691, align 4
@g1692 = internal global i32 1692, align 4
@g1693 = internal global i32 1693, align 4
@g1694 = internal global i32 1694, align 4
@g1695 = internal global i32 1695, align 4
@g1696 = internal global i32 1696, align 4
@g1697 = internal global i32 1697, align 4
@g1698 = internal global i32 1698, align 4
@g1699 = internal global i32 1699, align 4
@g1700 = internal global i32 1700, align 4
@g1701 = internal global i32 1701, align 4
@g1702 = internal global i32 1702, align 4
@g1703 = internal global i32 1703, align 4
@g1704 = internal global i32 1704, align 4
@g1705 = internal global i32 1705, align 4
@g1706 = internal global i32 1706, align 4
@g1707 = internal global i32 1707, align 4
@g1708 = internal global i32 1708, align 4
@g1709 = internal global i32 1709, align 4
@g1710 = internal global i32 1710, align 4
@g1711 = internal global i32 1711, align 4
@g1712 = internal global i32 1712, align 4
@g1713 = internal global i32 1713, align 4
@g1714 = internal global i32 1714, align 4
@g1715 = internal global i32 1715, align 4
@g1716 = internal global i32 1716, align 4
@g1717 = internal global i32 1717, align 4
@g1718 = internal global i32 1718, align 4
@g1719 = internal global i32 1719, align 4
@g1720 = internal global i32 1720, align 4
@g1721 = internal global i32 1721, align 4
@g1722 = internal global i32 1722, align 4
@g1723 = internal global i32 1723, align 4
@g1724 = internal global i32 1724, align 4
@g1725 = internal global i32 1725, align 4
@g1726 = internal global i32 1726, align 4
@g1727 = internal global i32 1727, align 4
@g1728 = internal global i32 1728, align 4
@g1729 = internal global i32 1729, align 4
@g1730 = internal global i32 1730, align 4
@g1731 = internal global i32 1731, align 4
@g1732 = internal global i32 1732, align 4
@g1733 = internal global i32 1733, align 4
@g1734 = internal global i32 1734, align 4
@g1735 = internal global i32 1735, align 4
@g1736 = internal global i32 1736, align 4
@g1737 = internal global i32 1737, align 4
@g1738 = internal global i32 1738, align 4
@g1739 = internal global i32 1739, align 4
@g1740 = internal global i32 1740, align 4
@g1741 = internal global i32 1741, align 4
@g1742 = internal global i32 1742, align 4
@g1743 = internal global i32 1743, align 4
@g1744 = internal global i32 1744, align 4
@g1745 = internal global i32 1745, align 4
@g1746 = internal global i32 1746, align 4
@g1747 = internal global i32 1747, align 4
@g1748 = internal global i32 1748, align 4
@g1749 = internal global i32 1749, align 4
@g1750 = internal global i32 1750, align 4
@g1751 = internal global i32 1751, align 4
@g1752 = internal global i32 1752, align 4
@g1753 = internal global i32 1753, align 4
@g1754 = internal global i32 1754, align 4
@g1755 = internal global i32 1755, align 4
@g1756 = internal global i32 1756, align 4
@g1757 = internal global i32 1757, align 4
@g1758 = internal global i32 1758, align 4
@g1759 = internal global i32 1759, align 4
@g1760 = internal global i32 1760, align 4
@g1761 = internal global i32 1761, align 4
@g1762 = internal global i32 1762, align 4
@g1763 = internal global i32 1763, align 4
@g1764 = internal global i32 1764, align 4
@g1765 = internal global i32 1765, align 4
@g1766 = internal global i32 1766, align 4
@g1767 = internal global i32 1767, align 4
@g1768 = internal global i32 1768, align 4
@g1769 = internal global i32 1769, align 4
@g1770 = internal global i32 1770, align 4
@g1771 = internal global i32 1771, align 4
@g1772 = internal global i32 1772, align 4
@g1773 = internal global i32 1773, align 4
@g1774 = internal global i32 1774, align 4
@g1775 = internal global i32 1775, align 4
@g1776 = internal global i32 1776, align 4
@g1777 = internal global i32 1777, align 4
@g1778 = internal global i32 1778, align 4
@g1779 = internal global i32 1779, align 4
@g1780 = internal global i32 1780, align 4
@g1781 = internal global i32 1781, align 4
@g1782 = internal global i32 1782, align 4
@g1783 = internal global i32 1783, align 4
@g1784 = internal global i32 1784, align 4
@g1785 = internal global i32 1785, align 4
@g1786 = internal global i32 1786, align 4
@g1787 = internal global i32 1787, align 4
@g1788 = internal global i32 1788, align 4
@g1789 = internal global i32 1789, align 4
@g1790 = internal global i32 1790, align 4
@g1791 = internal global i32 1791, align 4
@g1792 = internal global i32 1792, align 4
@g1793 = internal global i32 1793, align 4
@g1794 = internal global i32 1794, align 4
@g1795 = internal global i32 1795, align 4
@g1796 = internal global i32 1796, align 4
@g1797 = internal global i32 1797, align 4
@g1798 = internal global i32 1798, align 4
@g1799 = internal global i32 1799, align 4
@g1800 = internal global i32 1800, align 4
@g1801 = internal global i32 1801, align 4
@g1802 = internal global i32 1802, align 4
@g1803 = internal global i32 1803, align 4
@g1804 = internal global i32 1804, align 4
@g1805 = internal global i32 1805, align 4
@g1806 = internal global i32 1806, align 4
@g1807 = internal global i32 1807, align 4
@g1808 = internal global i32 1808, align 4
@g1809 = internal global i32 1809, align 4
@g1810 = internal global i32 1810, align 4
@g1811 = internal global i32 1811, align 4
@g1812 = internal global i32 1812, align 4
@g1813 = internal global i32 1813, align 4
@g1814 = internal global i32 1814, align 4
@g1815 = internal global i32 1815, align 4
@g1816 = internal global i32 1816, align 4
@g1817 = internal global i32 1817, align 4
@g1818 = internal global i32 1818, align 4
@g1819 = internal global i32 1819, align 4
@g1820 = internal global i32 1820, align 4
@g1821 = internal global i32 1821, align 4
@g1822 = internal global i32 1822, align 4
@g1823 = internal global i32 1823, align 4
@g1824 = internal global i32 1824, align 4
@g1825 = internal global i32 1825, align 4
@g1826 = internal global i32 1826, align 4
@g1827 = internal global i32 1827, align 4
@g1828 = internal global i32 1828, align 4
@g1829 = internal global i32 1829, align 4
@g1830 = internal global i32 1830, align 4
@g1831 = internal global i32 1831, align 4
@g1832 = internal global i32 1832, align 4
@g1833 = internal global i32 1833, align 4
@g1834 = internal global i32 1834, align 4
@g1835 = internal global i32 1835, align 4
@g1836 = internal global i32 1836, align 4
@g1837 = internal global i32 1837, align 4
@g1838 = internal global i32 1838, align 4
@g1839 = internal global i32 1839, align 4
@g1840 = internal global i32 1840, align 4
@g1841 = internal global i32 1841, align 4
@g1842 = internal global i32 1842, align 4
@g1843 = internal global i32 1843, align 4
@g1844 = internal global i32 1844, align 4
@g1845 = internal global i32 1845, align 4
@g1846 = internal global i32 1846, align 4
@g1847 = internal global i32 1847, align 4
@g1848 = internal global i32 1848, align 4
@g1849 = internal global i32 1849, align 4
@g1850 = internal global i32 1850, align 4
@g1851 = internal global i32 1851, align 4
@g1852 = internal global i32 1852, align 4
@g1853 = internal global i32 1853, align 4
@g1854 = internal global i32 1854, align 4
@g1855 = internal global i32 1855, align 4
@g1856 = internal global i32 1856, align 4
@g1857 = internal global i32 1857, align 4
@g1858 = internal global i32 1858, align 4
@g1859 = internal global i32 1859, align 4
@g1860 = internal global i32 1860, align 4
@g1861 = internal global i32 1861, align 4
@g1862 = internal global i32 1862, align 4
@g1863 = internal global i32 1863, align 4
@g1864 = internal global i32 1864, align 4
@g1865 = internal global i32 1865, align 4
@g1866 = internal global i32 1866, align 4
@g1867 = internal global i32 1867, align 4
@g1868 = internal global i32 1868, align 4
@g1869 = internal global i32 1869, align 4
@g1870 = internal global i32 1870, align 4
@g1871 = internal global i32 1871, align 4
@g1872 = internal global i32 1872, align 4
@g1873 = internal global i32 1873, align 4
@g1874 = internal global i32 1874, align 4
@g1875 = internal global i32 1875, align 4
@g1876 = internal global i32 1876, align 4
@g1877 = internal global i32 1877, align 4
@g1878 = internal global i32 1878, align 4
@g1879 = internal global i32 1879, align 4
@g1880 = internal global i32 1880, align 4
@g1881 = internal global i32 1881, align 4
@g1882 = internal global i32 1882, align 4
@g1883 = internal global i32 1883, align 4
@g1884 = internal global i32 1884, align 4
@g1885 = internal global i32 1885, align 4
@g1886 = internal global i32 1886, align 4
@g1887 = internal global i32 1887, align 4
@g1888 = internal global i32 1888, align 4
@g1889 = internal global i32 1889, align 4
@g1890 = internal global i32 1890, align 4
@g1891 = internal global i32 1891, align 4
@g1892 = internal global i32 1892, align 4
@g1893 = internal global i32 1893, align 4
@g1894 = internal global i32 1894, align 4
@g1895 = internal global i32 1895, align 4
@g1896 = internal global i32 1896, align 4
@g1897 = internal global i32 1897, align 4
@g1898 = internal global i32 1898, align 4
@g1899 = internal global i32 1899, align 4
@g1900 = internal global i32 1900, align 4
@g1901 = internal global i32 1901, align 4
@g1902 = internal global i32 1902, align 4
@g1903 = internal global i32 1903, align 4
@g1904 = internal global i32 1904, align 4
@g1905 = internal global i32 1905, align 4
@g1906 = internal global i32 1906, align 4
@g1907 = internal global i32 1907, align 4
@g1908 = internal global i32 1908, align 4
@g1909 = internal global i32 1909, align 4
@g1910 = internal global i32 1910, align 4
@g1911 = internal global i32 1911, align 4
@g1912 = internal global i32 1912, align 4
@g1913 = internal global i32 1913, align 4
@g1914 = internal global i32 1914, align 4
@g1915 = internal global i32 1915, align 4
@g1916 = internal global i32 1916, align 4
@g1917 = internal global i32 1917, align 4
@g1918 = internal global i32 1918, align 4
@g1919 = internal global i32 1919, align 4
@g1920 = internal global i32 1920, align 4
@g1921 = internal global i32 1921, align 4
@g1922 = internal global i32 1922, align 4
@g1923 = internal global i32 1923, align 4
@g1924 = internal global i32 1924, align 4
@g1925 = internal global i32 1925, align 4
@g1926 = internal global i32 1926, align 4
@g1927 = internal global i32 1927, align 4
@g1928 = internal global i32 1928, align 4
@g1929 = internal global i32 1929, align 4
@g1930 = internal global i32 1930, align 4
@g1931 = internal global i32 1931, align 4
@g1932 = internal global i32 1932, align 4
@g1933 = internal global i32 1933, align 4
@g1934 = internal global i32 1934, align 4
@g1935 = internal global i32 1935, align 4
@g1936 = internal global i32 1936, align 4
@g1937 = internal global i32 1937, align 4
@g1938 = internal global i32 1938, align 4
@g1939 = internal global i32 1939, align 4
@g1940 = internal global i32 1940, align 4
@g1941 = internal global i32 1941, align 4
@g1942 = internal global i32 1942, align 4
@g1943 = internal global i32 1943, align 4
@g1944 = internal global i32 1944, align 4
@g1945 = internal global i32 1945, align 4
@g1946 = internal global i32 1946, align 4
@g1947 = internal global i32 1947, align 4
@g1948 = internal global i32 1948, align 4
@g1949 = internal global i32 1949, align 4
@g1950 = internal global i32 1950, align 4
@g1951 = internal global i32 1951, align 4
@g1952 = internal global i32 1952, align 4
@g1953 = internal global i32 1953, align 4
@g1954 = internal global i32 1954, align 4
@g1955 = internal global i32 1955, align 4
@g1956 = internal global i32 1956, align 4
@g1957 = internal global i32 1957, align 4
@g1958 = internal global i32 1958, align 4
@g1959 = internal global i32 1959, align 4
@g1960 = internal global i32 1960, align 4
@g1961 = internal global i32 1961, align 4
@g1962 = internal global i32 1962, align 4
@g1963 = internal global i32 1963, align 4
@g1964 = internal global i32 1964, align 4
@g1965 = internal global i32 1965, align 4
@g1966 = internal global i32 1966, align 4
@g1967 = internal global i32 1967, align 4
@g1968 = internal global i32 1968, align 4
@g1969 = internal global i32 1969, align 4
@g1970 = internal global i32 1970, align 4
@g1971 = internal global i32 1971, align 4
@g1972 = internal global i32 1972, align 4
@g1973 = internal global i32 1973, align 4
@g1974 = internal global i32 1974, align 4
@g1975 = internal global i32 1975, align 4
@g1976 = internal global i32 1976, align 4
@g1977 = internal global i32 1977, align 4
@g1978 = internal global i32 1978, align 4
@g1979 = internal global i32 1979, align 4
@g1980 = internal global i32 1980, align 4
@g1981 = internal global i32 1981, align 4
@g1982 = internal global i32 1982, align 4
@g1983 = internal global i32 1983, align 4
@g1984 = internal global i32 1984, align 4
@g1985 = internal global i32 1985, align 4
@g1986 = internal global i32 1986, align 4
@g1987 = internal global i32 1987, align 4
@g1988 = internal global i32 1988, align 4
@g1989 = internal global i32 1989, align 4
@g1990 = internal global i32 1990, align 4
@g1991 = internal global i32 1991, align 4
@g1992 = internal global i32 1992, align 4
@g1993 = internal global i32 1993, align 4
@g1994 = internal global i32 1994, align 4
@g1995 = internal global i32 1995, align 4
@g1996 = internal global i32 1996, align 4
@g1997 = internal global i32 1997, align 4
@g1998 = internal global i32 1998, align 4
@g1999 = internal global i32 1999, align 4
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
define void @set500(i32 %v) {
  store i32 %v, ptr @g500, align 4
  ret void
}
define i32 @get500() {
  %v = load i32, ptr @g500, align 4
  ret i32 %v
}
define void @set501(i32 %v) {
  store i32 %v, ptr @g501, align 4
  ret void
}
define i32 @get501() {
  %v = load i32, ptr @g501, align 4
  ret i32 %v
}
define void @set502(i32 %v) {
  store i32 %v, ptr @g502, align 4
  ret void
}
define i32 @get502() {
  %v = load i32, ptr @g502, align 4
  ret i32 %v
}
define void @set503(i32 %v) {
  store i32 %v, ptr @g503, align 4
  ret void
}
define i32 @get503() {
  %v = load i32, ptr @g503, align 4
  ret i32 %v
}
define void @set504(i32 %v) {
  store i32 %v, ptr @g504, align 4
  ret void
}
define i32 @get504() {
  %v = load i32, ptr @g504, align 4
  ret i32 %v
}
define void @set505(i32 %v) {
  store i32 %v, ptr @g505, align 4
  ret void
}
define i32 @get505() {
  %v = load i32, ptr @g505, align 4
  ret i32 %v
}
define void @set506(i32 %v) {
  store i32 %v, ptr @g506, align 4
  ret void
}
define i32 @get506() {
  %v = load i32, ptr @g506, align 4
  ret i32 %v
}
define void @set507(i32 %v) {
  store i32 %v, ptr @g507, align 4
  ret void
}
define i32 @get507() {
  %v = load i32, ptr @g507, align 4
  ret i32 %v
}
define void @set508(i32 %v) {
  store i32 %v, ptr @g508, align 4
  ret void
}
define i32 @get508() {
  %v = load i32, ptr @g508, align 4
  ret i32 %v
}
define void @set509(i32 %v) {
  store i32 %v, ptr @g509, align 4
  ret void
}
define i32 @get509() {
  %v = load i32, ptr @g509, align 4
  ret i32 %v
}
define void @set510(i32 %v) {
  store i32 %v, ptr @g510, align 4
  ret void
}
define i32 @get510() {
  %v = load i32, ptr @g510, align 4
  ret i32 %v
}
define void @set511(i32 %v) {
  store i32 %v, ptr @g511, align 4
  ret void
}
define i32 @get511() {
  %v = load i32, ptr @g511, align 4
  ret i32 %v
}
define void @set512(i32 %v) {
  store i32 %v, ptr @g512, align 4
  ret void
}
define i32 @get512() {
  %v = load i32, ptr @g512, align 4
  ret i32 %v
}
define void @set513(i32 %v) {
  store i32 %v, ptr @g513, align 4
  ret void
}
define i32 @get513() {
  %v = load i32, ptr @g513, align 4
  ret i32 %v
}
define void @set514(i32 %v) {
  store i32 %v, ptr @g514, align 4
  ret void
}
define i32 @get514() {
  %v = load i32, ptr @g514, align 4
  ret i32 %v
}
define void @set515(i32 %v) {
  store i32 %v, ptr @g515, align 4
  ret void
}
define i32 @get515() {
  %v = load i32, ptr @g515, align 4
  ret i32 %v
}
define void @set516(i32 %v) {
  store i32 %v, ptr @g516, align 4
  ret void
}
define i32 @get516() {
  %v = load i32, ptr @g516, align 4
  ret i32 %v
}
define void @set517(i32 %v) {
  store i32 %v, ptr @g517, align 4
  ret void
}
define i32 @get517() {
  %v = load i32, ptr @g517, align 4
  ret i32 %v
}
define void @set518(i32 %v) {
  store i32 %v, ptr @g518, align 4
  ret void
}
define i32 @get518() {
  %v = load i32, ptr @g518, align 4
  ret i32 %v
}
define void @set519(i32 %v) {
  store i32 %v, ptr @g519, align 4
  ret void
}
define i32 @get519() {
  %v = load i32, ptr @g519, align 4
  ret i32 %v
}
define void @set520(i32 %v) {
  store i32 %v, ptr @g520, align 4
  ret void
}
define i32 @get520() {
  %v = load i32, ptr @g520, align 4
  ret i32 %v
}
define void @set521(i32 %v) {
  store i32 %v, ptr @g521, align 4
  ret void
}
define i32 @get521() {
  %v = load i32, ptr @g521, align 4
  ret i32 %v
}
define void @set522(i32 %v) {
  store i32 %v, ptr @g522, align 4
  ret void
}
define i32 @get522() {
  %v = load i32, ptr @g522, align 4
  ret i32 %v
}
define void @set523(i32 %v) {
  store i32 %v, ptr @g523, align 4
  ret void
}
define i32 @get523() {
  %v = load i32, ptr @g523, align 4
  ret i32 %v
}
define void @set524(i32 %v) {
  store i32 %v, ptr @g524, align 4
  ret void
}
define i32 @get524() {
  %v = load i32, ptr @g524, align 4
  ret i32 %v
}
define void @set525(i32 %v) {
  store i32 %v, ptr @g525, align 4
  ret void
}
define i32 @get525() {
  %v = load i32, ptr @g525, align 4
  ret i32 %v
}
define void @set526(i32 %v) {
  store i32 %v, ptr @g526, align 4
  ret void
}
define i32 @get526() {
  %v = load i32, ptr @g526, align 4
  ret i32 %v
}
define void @set527(i32 %v) {
  store i32 %v, ptr @g527, align 4
  ret void
}
define i32 @get527() {
  %v = load i32, ptr @g527, align 4
  ret i32 %v
}
define void @set528(i32 %v) {
  store i32 %v, ptr @g528, align 4
  ret void
}
define i32 @get528() {
  %v = load i32, ptr @g528, align 4
  ret i32 %v
}
define void @set529(i32 %v) {
  store i32 %v, ptr @g529, align 4
  ret void
}
define i32 @get529() {
  %v = load i32, ptr @g529, align 4
  ret i32 %v
}
define void @set530(i32 %v) {
  store i32 %v, ptr @g530, align 4
  ret void
}
define i32 @get530() {
  %v = load i32, ptr @g530, align 4
  ret i32 %v
}
define void @set531(i32 %v) {
  store i32 %v, ptr @g531, align 4
  ret void
}
define i32 @get531() {
  %v = load i32, ptr @g531, align 4
  ret i32 %v
}
define void @set532(i32 %v) {
  store i32 %v, ptr @g532, align 4
  ret void
}
define i32 @get532() {
  %v = load i32, ptr @g532, align 4
  ret i32 %v
}
define void @set533(i32 %v) {
  store i32 %v, ptr @g533, align 4
  ret void
}
define i32 @get533() {
  %v = load i32, ptr @g533, align 4
  ret i32 %v
}
define void @set534(i32 %v) {
  store i32 %v, ptr @g534, align 4
  ret void
}
define i32 @get534() {
  %v = load i32, ptr @g534, align 4
  ret i32 %v
}
define void @set535(i32 %v) {
  store i32 %v, ptr @g535, align 4
  ret void
}
define i32 @get535() {
  %v = load i32, ptr @g535, align 4
  ret i32 %v
}
define void @set536(i32 %v) {
  store i32 %v, ptr @g536, align 4
  ret void
}
define i32 @get536() {
  %v = load i32, ptr @g536, align 4
  ret i32 %v
}
define void @set537(i32 %v) {
  store i32 %v, ptr @g537, align 4
  ret void
}
define i32 @get537() {
  %v = load i32, ptr @g537, align 4
  ret i32 %v
}
define void @set538(i32 %v) {
  store i32 %v, ptr @g538, align 4
  ret void
}
define i32 @get538() {
  %v = load i32, ptr @g538, align 4
  ret i32 %v
}
define void @set539(i32 %v) {
  store i32 %v, ptr @g539, align 4
  ret void
}
define i32 @get539() {
  %v = load i32, ptr @g539, align 4
  ret i32 %v
}
define void @set540(i32 %v) {
  store i32 %v, ptr @g540, align 4
  ret void
}
define i32 @get540() {
  %v = load i32, ptr @g540, align 4
  ret i32 %v
}
define void @set541(i32 %v) {
  store i32 %v, ptr @g541, align 4
  ret void
}
define i32 @get541() {
  %v = load i32, ptr @g541, align 4
  ret i32 %v
}
define void @set542(i32 %v) {
  store i32 %v, ptr @g542, align 4
  ret void
}
define i32 @get542() {
  %v = load i32, ptr @g542, align 4
  ret i32 %v
}
define void @set543(i32 %v) {
  store i32 %v, ptr @g543, align 4
  ret void
}
define i32 @get543() {
  %v = load i32, ptr @g543, align 4
  ret i32 %v
}
define void @set544(i32 %v) {
  store i32 %v, ptr @g544, align 4
  ret void
}
define i32 @get544() {
  %v = load i32, ptr @g544, align 4
  ret i32 %v
}
define void @set545(i32 %v) {
  store i32 %v, ptr @g545, align 4
  ret void
}
define i32 @get545() {
  %v = load i32, ptr @g545, align 4
  ret i32 %v
}
define void @set546(i32 %v) {
  store i32 %v, ptr @g546, align 4
  ret void
}
define i32 @get546() {
  %v = load i32, ptr @g546, align 4
  ret i32 %v
}
define void @set547(i32 %v) {
  store i32 %v, ptr @g547, align 4
  ret void
}
define i32 @get547() {
  %v = load i32, ptr @g547, align 4
  ret i32 %v
}
define void @set548(i32 %v) {
  store i32 %v, ptr @g548, align 4
  ret void
}
define i32 @get548() {
  %v = load i32, ptr @g548, align 4
  ret i32 %v
}
define void @set549(i32 %v) {
  store i32 %v, ptr @g549, align 4
  ret void
}
define i32 @get549() {
  %v = load i32, ptr @g549, align 4
  ret i32 %v
}
define void @set550(i32 %v) {
  store i32 %v, ptr @g550, align 4
  ret void
}
define i32 @get550() {
  %v = load i32, ptr @g550, align 4
  ret i32 %v
}
define void @set551(i32 %v) {
  store i32 %v, ptr @g551, align 4
  ret void
}
define i32 @get551() {
  %v = load i32, ptr @g551, align 4
  ret i32 %v
}
define void @set552(i32 %v) {
  store i32 %v, ptr @g552, align 4
  ret void
}
define i32 @get552() {
  %v = load i32, ptr @g552, align 4
  ret i32 %v
}
define void @set553(i32 %v) {
  store i32 %v, ptr @g553, align 4
  ret void
}
define i32 @get553() {
  %v = load i32, ptr @g553, align 4
  ret i32 %v
}
define void @set554(i32 %v) {
  store i32 %v, ptr @g554, align 4
  ret void
}
define i32 @get554() {
  %v = load i32, ptr @g554, align 4
  ret i32 %v
}
define void @set555(i32 %v) {
  store i32 %v, ptr @g555, align 4
  ret void
}
define i32 @get555() {
  %v = load i32, ptr @g555, align 4
  ret i32 %v
}
define void @set556(i32 %v) {
  store i32 %v, ptr @g556, align 4
  ret void
}
define i32 @get556() {
  %v = load i32, ptr @g556, align 4
  ret i32 %v
}
define void @set557(i32 %v) {
  store i32 %v, ptr @g557, align 4
  ret void
}
define i32 @get557() {
  %v = load i32, ptr @g557, align 4
  ret i32 %v
}
define void @set558(i32 %v) {
  store i32 %v, ptr @g558, align 4
  ret void
}
define i32 @get558() {
  %v = load i32, ptr @g558, align 4
  ret i32 %v
}
define void @set559(i32 %v) {
  store i32 %v, ptr @g559, align 4
  ret void
}
define i32 @get559() {
  %v = load i32, ptr @g559, align 4
  ret i32 %v
}
define void @set560(i32 %v) {
  store i32 %v, ptr @g560, align 4
  ret void
}
define i32 @get560() {
  %v = load i32, ptr @g560, align 4
  ret i32 %v
}
define void @set561(i32 %v) {
  store i32 %v, ptr @g561, align 4
  ret void
}
define i32 @get561() {
  %v = load i32, ptr @g561, align 4
  ret i32 %v
}
define void @set562(i32 %v) {
  store i32 %v, ptr @g562, align 4
  ret void
}
define i32 @get562() {
  %v = load i32, ptr @g562, align 4
  ret i32 %v
}
define void @set563(i32 %v) {
  store i32 %v, ptr @g563, align 4
  ret void
}
define i32 @get563() {
  %v = load i32, ptr @g563, align 4
  ret i32 %v
}
define void @set564(i32 %v) {
  store i32 %v, ptr @g564, align 4
  ret void
}
define i32 @get564() {
  %v = load i32, ptr @g564, align 4
  ret i32 %v
}
define void @set565(i32 %v) {
  store i32 %v, ptr @g565, align 4
  ret void
}
define i32 @get565() {
  %v = load i32, ptr @g565, align 4
  ret i32 %v
}
define void @set566(i32 %v) {
  store i32 %v, ptr @g566, align 4
  ret void
}
define i32 @get566() {
  %v = load i32, ptr @g566, align 4
  ret i32 %v
}
define void @set567(i32 %v) {
  store i32 %v, ptr @g567, align 4
  ret void
}
define i32 @get567() {
  %v = load i32, ptr @g567, align 4
  ret i32 %v
}
define void @set568(i32 %v) {
  store i32 %v, ptr @g568, align 4
  ret void
}
define i32 @get568() {
  %v = load i32, ptr @g568, align 4
  ret i32 %v
}
define void @set569(i32 %v) {
  store i32 %v, ptr @g569, align 4
  ret void
}
define i32 @get569() {
  %v = load i32, ptr @g569, align 4
  ret i32 %v
}
define void @set570(i32 %v) {
  store i32 %v, ptr @g570, align 4
  ret void
}
define i32 @get570() {
  %v = load i32, ptr @g570, align 4
  ret i32 %v
}
define void @set571(i32 %v) {
  store i32 %v, ptr @g571, align 4
  ret void
}
define i32 @get571() {
  %v = load i32, ptr @g571, align 4
  ret i32 %v
}
define void @set572(i32 %v) {
  store i32 %v, ptr @g572, align 4
  ret void
}
define i32 @get572() {
  %v = load i32, ptr @g572, align 4
  ret i32 %v
}
define void @set573(i32 %v) {
  store i32 %v, ptr @g573, align 4
  ret void
}
define i32 @get573() {
  %v = load i32, ptr @g573, align 4
  ret i32 %v
}
define void @set574(i32 %v) {
  store i32 %v, ptr @g574, align 4
  ret void
}
define i32 @get574() {
  %v = load i32, ptr @g574, align 4
  ret i32 %v
}
define void @set575(i32 %v) {
  store i32 %v, ptr @g575, align 4
  ret void
}
define i32 @get575() {
  %v = load i32, ptr @g575, align 4
  ret i32 %v
}
define void @set576(i32 %v) {
  store i32 %v, ptr @g576, align 4
  ret void
}
define i32 @get576() {
  %v = load i32, ptr @g576, align 4
  ret i32 %v
}
define void @set577(i32 %v) {
  store i32 %v, ptr @g577, align 4
  ret void
}
define i32 @get577() {
  %v = load i32, ptr @g577, align 4
  ret i32 %v
}
define void @set578(i32 %v) {
  store i32 %v, ptr @g578, align 4
  ret void
}
define i32 @get578() {
  %v = load i32, ptr @g578, align 4
  ret i32 %v
}
define void @set579(i32 %v) {
  store i32 %v, ptr @g579, align 4
  ret void
}
define i32 @get579() {
  %v = load i32, ptr @g579, align 4
  ret i32 %v
}
define void @set580(i32 %v) {
  store i32 %v, ptr @g580, align 4
  ret void
}
define i32 @get580() {
  %v = load i32, ptr @g580, align 4
  ret i32 %v
}
define void @set581(i32 %v) {
  store i32 %v, ptr @g581, align 4
  ret void
}
define i32 @get581() {
  %v = load i32, ptr @g581, align 4
  ret i32 %v
}
define void @set582(i32 %v) {
  store i32 %v, ptr @g582, align 4
  ret void
}
define i32 @get582() {
  %v = load i32, ptr @g582, align 4
  ret i32 %v
}
define void @set583(i32 %v) {
  store i32 %v, ptr @g583, align 4
  ret void
}
define i32 @get583() {
  %v = load i32, ptr @g583, align 4
  ret i32 %v
}
define void @set584(i32 %v) {
  store i32 %v, ptr @g584, align 4
  ret void
}
define i32 @get584() {
  %v = load i32, ptr @g584, align 4
  ret i32 %v
}
define void @set585(i32 %v) {
  store i32 %v, ptr @g585, align 4
  ret void
}
define i32 @get585() {
  %v = load i32, ptr @g585, align 4
  ret i32 %v
}
define void @set586(i32 %v) {
  store i32 %v, ptr @g586, align 4
  ret void
}
define i32 @get586() {
  %v = load i32, ptr @g586, align 4
  ret i32 %v
}
define void @set587(i32 %v) {
  store i32 %v, ptr @g587, align 4
  ret void
}
define i32 @get587() {
  %v = load i32, ptr @g587, align 4
  ret i32 %v
}
define void @set588(i32 %v) {
  store i32 %v, ptr @g588, align 4
  ret void
}
define i32 @get588() {
  %v = load i32, ptr @g588, align 4
  ret i32 %v
}
define void @set589(i32 %v) {
  store i32 %v, ptr @g589, align 4
  ret void
}
define i32 @get589() {
  %v = load i32, ptr @g589, align 4
  ret i32 %v
}
define void @set590(i32 %v) {
  store i32 %v, ptr @g590, align 4
  ret void
}
define i32 @get590() {
  %v = load i32, ptr @g590, align 4
  ret i32 %v
}
define void @set591(i32 %v) {
  store i32 %v, ptr @g591, align 4
  ret void
}
define i32 @get591() {
  %v = load i32, ptr @g591, align 4
  ret i32 %v
}
define void @set592(i32 %v) {
  store i32 %v, ptr @g592, align 4
  ret void
}
define i32 @get592() {
  %v = load i32, ptr @g592, align 4
  ret i32 %v
}
define void @set593(i32 %v) {
  store i32 %v, ptr @g593, align 4
  ret void
}
define i32 @get593() {
  %v = load i32, ptr @g593, align 4
  ret i32 %v
}
define void @set594(i32 %v) {
  store i32 %v, ptr @g594, align 4
  ret void
}
define i32 @get594() {
  %v = load i32, ptr @g594, align 4
  ret i32 %v
}
define void @set595(i32 %v) {
  store i32 %v, ptr @g595, align 4
  ret void
}
define i32 @get595() {
  %v = load i32, ptr @g595, align 4
  ret i32 %v
}
define void @set596(i32 %v) {
  store i32 %v, ptr @g596, align 4
  ret void
}
define i32 @get596() {
  %v = load i32, ptr @g596, align 4
  ret i32 %v
}
define void @set597(i32 %v) {
  store i32 %v, ptr @g597, align 4
  ret void
}
define i32 @get597() {
  %v = load i32, ptr @g597, align 4
  ret i32 %v
}
define void @set598(i32 %v) {
  store i32 %v, ptr @g598, align 4
  ret void
}
define i32 @get598() {
  %v = load i32, ptr @g598, align 4
  ret i32 %v
}
define void @set599(i32 %v) {
  store i32 %v, ptr @g599, align 4
  ret void
}
define i32 @get599() {
  %v = load i32, ptr @g599, align 4
  ret i32 %v
}
define void @set600(i32 %v) {
  store i32 %v, ptr @g600, align 4
  ret void
}
define i32 @get600() {
  %v = load i32, ptr @g600, align 4
  ret i32 %v
}
define void @set601(i32 %v) {
  store i32 %v, ptr @g601, align 4
  ret void
}
define i32 @get601() {
  %v = load i32, ptr @g601, align 4
  ret i32 %v
}
define void @set602(i32 %v) {
  store i32 %v, ptr @g602, align 4
  ret void
}
define i32 @get602() {
  %v = load i32, ptr @g602, align 4
  ret i32 %v
}
define void @set603(i32 %v) {
  store i32 %v, ptr @g603, align 4
  ret void
}
define i32 @get603() {
  %v = load i32, ptr @g603, align 4
  ret i32 %v
}
define void @set604(i32 %v) {
  store i32 %v, ptr @g604, align 4
  ret void
}
define i32 @get604() {
  %v = load i32, ptr @g604, align 4
  ret i32 %v
}
define void @set605(i32 %v) {
  store i32 %v, ptr @g605, align 4
  ret void
}
define i32 @get605() {
  %v = load i32, ptr @g605, align 4
  ret i32 %v
}
define void @set606(i32 %v) {
  store i32 %v, ptr @g606, align 4
  ret void
}
define i32 @get606() {
  %v = load i32, ptr @g606, align 4
  ret i32 %v
}
define void @set607(i32 %v) {
  store i32 %v, ptr @g607, align 4
  ret void
}
define i32 @get607() {
  %v = load i32, ptr @g607, align 4
  ret i32 %v
}
define void @set608(i32 %v) {
  store i32 %v, ptr @g608, align 4
  ret void
}
define i32 @get608() {
  %v = load i32, ptr @g608, align 4
  ret i32 %v
}
define void @set609(i32 %v) {
  store i32 %v, ptr @g609, align 4
  ret void
}
define i32 @get609() {
  %v = load i32, ptr @g609, align 4
  ret i32 %v
}
define void @set610(i32 %v) {
  store i32 %v, ptr @g610, align 4
  ret void
}
define i32 @get610() {
  %v = load i32, ptr @g610, align 4
  ret i32 %v
}
define void @set611(i32 %v) {
  store i32 %v, ptr @g611, align 4
  ret void
}
define i32 @get611() {
  %v = load i32, ptr @g611, align 4
  ret i32 %v
}
define void @set612(i32 %v) {
  store i32 %v, ptr @g612, align 4
  ret void
}
define i32 @get612() {
  %v = load i32, ptr @g612, align 4
  ret i32 %v
}
define void @set613(i32 %v) {
  store i32 %v, ptr @g613, align 4
  ret void
}
define i32 @get613() {
  %v = load i32, ptr @g613, align 4
  ret i32 %v
}
define void @set614(i32 %v) {
  store i32 %v, ptr @g614, align 4
  ret void
}
define i32 @get614() {
  %v = load i32, ptr @g614, align 4
  ret i32 %v
}
define void @set615(i32 %v) {
  store i32 %v, ptr @g615, align 4
  ret void
}
define i32 @get615() {
  %v = load i32, ptr @g615, align 4
  ret i32 %v
}
define void @set616(i32 %v) {
  store i32 %v, ptr @g616, align 4
  ret void
}
define i32 @get616() {
  %v = load i32, ptr @g616, align 4
  ret i32 %v
}
define void @set617(i32 %v) {
  store i32 %v, ptr @g617, align 4
  ret void
}
define i32 @get617() {
  %v = load i32, ptr @g617, align 4
  ret i32 %v
}
define void @set618(i32 %v) {
  store i32 %v, ptr @g618, align 4
  ret void
}
define i32 @get618() {
  %v = load i32, ptr @g618, align 4
  ret i32 %v
}
define void @set619(i32 %v) {
  store i32 %v, ptr @g619, align 4
  ret void
}
define i32 @get619() {
  %v = load i32, ptr @g619, align 4
  ret i32 %v
}
define void @set620(i32 %v) {
  store i32 %v, ptr @g620, align 4
  ret void
}
define i32 @get620() {
  %v = load i32, ptr @g620, align 4
  ret i32 %v
}
define void @set621(i32 %v) {
  store i32 %v, ptr @g621, align 4
  ret void
}
define i32 @get621() {
  %v = load i32, ptr @g621, align 4
  ret i32 %v
}
define void @set622(i32 %v) {
  store i32 %v, ptr @g622, align 4
  ret void
}
define i32 @get622() {
  %v = load i32, ptr @g622, align 4
  ret i32 %v
}
define void @set623(i32 %v) {
  store i32 %v, ptr @g623, align 4
  ret void
}
define i32 @get623() {
  %v = load i32, ptr @g623, align 4
  ret i32 %v
}
define void @set624(i32 %v) {
  store i32 %v, ptr @g624, align 4
  ret void
}
define i32 @get624() {
  %v = load i32, ptr @g624, align 4
  ret i32 %v
}
define void @set625(i32 %v) {
  store i32 %v, ptr @g625, align 4
  ret void
}
define i32 @get625() {
  %v = load i32, ptr @g625, align 4
  ret i32 %v
}
define void @set626(i32 %v) {
  store i32 %v, ptr @g626, align 4
  ret void
}
define i32 @get626() {
  %v = load i32, ptr @g626, align 4
  ret i32 %v
}
define void @set627(i32 %v) {
  store i32 %v, ptr @g627, align 4
  ret void
}
define i32 @get627() {
  %v = load i32, ptr @g627, align 4
  ret i32 %v
}
define void @set628(i32 %v) {
  store i32 %v, ptr @g628, align 4
  ret void
}
define i32 @get628() {
  %v = load i32, ptr @g628, align 4
  ret i32 %v
}
define void @set629(i32 %v) {
  store i32 %v, ptr @g629, align 4
  ret void
}
define i32 @get629() {
  %v = load i32, ptr @g629, align 4
  ret i32 %v
}
define void @set630(i32 %v) {
  store i32 %v, ptr @g630, align 4
  ret void
}
define i32 @get630() {
  %v = load i32, ptr @g630, align 4
  ret i32 %v
}
define void @set631(i32 %v) {
  store i32 %v, ptr @g631, align 4
  ret void
}
define i32 @get631() {
  %v = load i32, ptr @g631, align 4
  ret i32 %v
}
define void @set632(i32 %v) {
  store i32 %v, ptr @g632, align 4
  ret void
}
define i32 @get632() {
  %v = load i32, ptr @g632, align 4
  ret i32 %v
}
define void @set633(i32 %v) {
  store i32 %v, ptr @g633, align 4
  ret void
}
define i32 @get633() {
  %v = load i32, ptr @g633, align 4
  ret i32 %v
}
define void @set634(i32 %v) {
  store i32 %v, ptr @g634, align 4
  ret void
}
define i32 @get634() {
  %v = load i32, ptr @g634, align 4
  ret i32 %v
}
define void @set635(i32 %v) {
  store i32 %v, ptr @g635, align 4
  ret void
}
define i32 @get635() {
  %v = load i32, ptr @g635, align 4
  ret i32 %v
}
define void @set636(i32 %v) {
  store i32 %v, ptr @g636, align 4
  ret void
}
define i32 @get636() {
  %v = load i32, ptr @g636, align 4
  ret i32 %v
}
define void @set637(i32 %v) {
  store i32 %v, ptr @g637, align 4
  ret void
}
define i32 @get637() {
  %v = load i32, ptr @g637, align 4
  ret i32 %v
}
define void @set638(i32 %v) {
  store i32 %v, ptr @g638, align 4
  ret void
}
define i32 @get638() {
  %v = load i32, ptr @g638, align 4
  ret i32 %v
}
define void @set639(i32 %v) {
  store i32 %v, ptr @g639, align 4
  ret void
}
define i32 @get639() {
  %v = load i32, ptr @g639, align 4
  ret i32 %v
}
define void @set640(i32 %v) {
  store i32 %v, ptr @g640, align 4
  ret void
}
define i32 @get640() {
  %v = load i32, ptr @g640, align 4
  ret i32 %v
}
define void @set641(i32 %v) {
  store i32 %v, ptr @g641, align 4
  ret void
}
define i32 @get641() {
  %v = load i32, ptr @g641, align 4
  ret i32 %v
}
define void @set642(i32 %v) {
  store i32 %v, ptr @g642, align 4
  ret void
}
define i32 @get642() {
  %v = load i32, ptr @g642, align 4
  ret i32 %v
}
define void @set643(i32 %v) {
  store i32 %v, ptr @g643, align 4
  ret void
}
define i32 @get643() {
  %v = load i32, ptr @g643, align 4
  ret i32 %v
}
define void @set644(i32 %v) {
  store i32 %v, ptr @g644, align 4
  ret void
}
define i32 @get644() {
  %v = load i32, ptr @g644, align 4
  ret i32 %v
}
define void @set645(i32 %v) {
  store i32 %v, ptr @g645, align 4
  ret void
}
define i32 @get645() {
  %v = load i32, ptr @g645, align 4
  ret i32 %v
}
define void @set646(i32 %v) {
  store i32 %v, ptr @g646, align 4
  ret void
}
define i32 @get646() {
  %v = load i32, ptr @g646, align 4
  ret i32 %v
}
define void @set647(i32 %v) {
  store i32 %v, ptr @g647, align 4
  ret void
}
define i32 @get647() {
  %v = load i32, ptr @g647, align 4
  ret i32 %v
}
define void @set648(i32 %v) {
  store i32 %v, ptr @g648, align 4
  ret void
}
define i32 @get648() {
  %v = load i32, ptr @g648, align 4
  ret i32 %v
}
define void @set649(i32 %v) {
  store i32 %v, ptr @g649, align 4
  ret void
}
define i32 @get649() {
  %v = load i32, ptr @g649, align 4
  ret i32 %v
}
define void @set650(i32 %v) {
  store i32 %v, ptr @g650, align 4
  ret void
}
define i32 @get650() {
  %v = load i32, ptr @g650, align 4
  ret i32 %v
}
define void @set651(i32 %v) {
  store i32 %v, ptr @g651, align 4
  ret void
}
define i32 @get651() {
  %v = load i32, ptr @g651, align 4
  ret i32 %v
}
define void @set652(i32 %v) {
  store i32 %v, ptr @g652, align 4
  ret void
}
define i32 @get652() {
  %v = load i32, ptr @g652, align 4
  ret i32 %v
}
define void @set653(i32 %v) {
  store i32 %v, ptr @g653, align 4
  ret void
}
define i32 @get653() {
  %v = load i32, ptr @g653, align 4
  ret i32 %v
}
define void @set654(i32 %v) {
  store i32 %v, ptr @g654, align 4
  ret void
}
define i32 @get654() {
  %v = load i32, ptr @g654, align 4
  ret i32 %v
}
define void @set655(i32 %v) {
  store i32 %v, ptr @g655, align 4
  ret void
}
define i32 @get655() {
  %v = load i32, ptr @g655, align 4
  ret i32 %v
}
define void @set656(i32 %v) {
  store i32 %v, ptr @g656, align 4
  ret void
}
define i32 @get656() {
  %v = load i32, ptr @g656, align 4
  ret i32 %v
}
define void @set657(i32 %v) {
  store i32 %v, ptr @g657, align 4
  ret void
}
define i32 @get657() {
  %v = load i32, ptr @g657, align 4
  ret i32 %v
}
define void @set658(i32 %v) {
  store i32 %v, ptr @g658, align 4
  ret void
}
define i32 @get658() {
  %v = load i32, ptr @g658, align 4
  ret i32 %v
}
define void @set659(i32 %v) {
  store i32 %v, ptr @g659, align 4
  ret void
}
define i32 @get659() {
  %v = load i32, ptr @g659, align 4
  ret i32 %v
}
define void @set660(i32 %v) {
  store i32 %v, ptr @g660, align 4
  ret void
}
define i32 @get660() {
  %v = load i32, ptr @g660, align 4
  ret i32 %v
}
define void @set661(i32 %v) {
  store i32 %v, ptr @g661, align 4
  ret void
}
define i32 @get661() {
  %v = load i32, ptr @g661, align 4
  ret i32 %v
}
define void @set662(i32 %v) {
  store i32 %v, ptr @g662, align 4
  ret void
}
define i32 @get662() {
  %v = load i32, ptr @g662, align 4
  ret i32 %v
}
define void @set663(i32 %v) {
  store i32 %v, ptr @g663, align 4
  ret void
}
define i32 @get663() {
  %v = load i32, ptr @g663, align 4
  ret i32 %v
}
define void @set664(i32 %v) {
  store i32 %v, ptr @g664, align 4
  ret void
}
define i32 @get664() {
  %v = load i32, ptr @g664, align 4
  ret i32 %v
}
define void @set665(i32 %v) {
  store i32 %v, ptr @g665, align 4
  ret void
}
define i32 @get665() {
  %v = load i32, ptr @g665, align 4
  ret i32 %v
}
define void @set666(i32 %v) {
  store i32 %v, ptr @g666, align 4
  ret void
}
define i32 @get666() {
  %v = load i32, ptr @g666, align 4
  ret i32 %v
}
define void @set667(i32 %v) {
  store i32 %v, ptr @g667, align 4
  ret void
}
define i32 @get667() {
  %v = load i32, ptr @g667, align 4
  ret i32 %v
}
define void @set668(i32 %v) {
  store i32 %v, ptr @g668, align 4
  ret void
}
define i32 @get668() {
  %v = load i32, ptr @g668, align 4
  ret i32 %v
}
define void @set669(i32 %v) {
  store i32 %v, ptr @g669, align 4
  ret void
}
define i32 @get669() {
  %v = load i32, ptr @g669, align 4
  ret i32 %v
}
define void @set670(i32 %v) {
  store i32 %v, ptr @g670, align 4
  ret void
}
define i32 @get670() {
  %v = load i32, ptr @g670, align 4
  ret i32 %v
}
define void @set671(i32 %v) {
  store i32 %v, ptr @g671, align 4
  ret void
}
define i32 @get671() {
  %v = load i32, ptr @g671, align 4
  ret i32 %v
}
define void @set672(i32 %v) {
  store i32 %v, ptr @g672, align 4
  ret void
}
define i32 @get672() {
  %v = load i32, ptr @g672, align 4
  ret i32 %v
}
define void @set673(i32 %v) {
  store i32 %v, ptr @g673, align 4
  ret void
}
define i32 @get673() {
  %v = load i32, ptr @g673, align 4
  ret i32 %v
}
define void @set674(i32 %v) {
  store i32 %v, ptr @g674, align 4
  ret void
}
define i32 @get674() {
  %v = load i32, ptr @g674, align 4
  ret i32 %v
}
define void @set675(i32 %v) {
  store i32 %v, ptr @g675, align 4
  ret void
}
define i32 @get675() {
  %v = load i32, ptr @g675, align 4
  ret i32 %v
}
define void @set676(i32 %v) {
  store i32 %v, ptr @g676, align 4
  ret void
}
define i32 @get676() {
  %v = load i32, ptr @g676, align 4
  ret i32 %v
}
define void @set677(i32 %v) {
  store i32 %v, ptr @g677, align 4
  ret void
}
define i32 @get677() {
  %v = load i32, ptr @g677, align 4
  ret i32 %v
}
define void @set678(i32 %v) {
  store i32 %v, ptr @g678, align 4
  ret void
}
define i32 @get678() {
  %v = load i32, ptr @g678, align 4
  ret i32 %v
}
define void @set679(i32 %v) {
  store i32 %v, ptr @g679, align 4
  ret void
}
define i32 @get679() {
  %v = load i32, ptr @g679, align 4
  ret i32 %v
}
define void @set680(i32 %v) {
  store i32 %v, ptr @g680, align 4
  ret void
}
define i32 @get680() {
  %v = load i32, ptr @g680, align 4
  ret i32 %v
}
define void @set681(i32 %v) {
  store i32 %v, ptr @g681, align 4
  ret void
}
define i32 @get681() {
  %v = load i32, ptr @g681, align 4
  ret i32 %v
}
define void @set682(i32 %v) {
  store i32 %v, ptr @g682, align 4
  ret void
}
define i32 @get682() {
  %v = load i32, ptr @g682, align 4
  ret i32 %v
}
define void @set683(i32 %v) {
  store i32 %v, ptr @g683, align 4
  ret void
}
define i32 @get683() {
  %v = load i32, ptr @g683, align 4
  ret i32 %v
}
define void @set684(i32 %v) {
  store i32 %v, ptr @g684, align 4
  ret void
}
define i32 @get684() {
  %v = load i32, ptr @g684, align 4
  ret i32 %v
}
define void @set685(i32 %v) {
  store i32 %v, ptr @g685, align 4
  ret void
}
define i32 @get685() {
  %v = load i32, ptr @g685, align 4
  ret i32 %v
}
define void @set686(i32 %v) {
  store i32 %v, ptr @g686, align 4
  ret void
}
define i32 @get686() {
  %v = load i32, ptr @g686, align 4
  ret i32 %v
}
define void @set687(i32 %v) {
  store i32 %v, ptr @g687, align 4
  ret void
}
define i32 @get687() {
  %v = load i32, ptr @g687, align 4
  ret i32 %v
}
define void @set688(i32 %v) {
  store i32 %v, ptr @g688, align 4
  ret void
}
define i32 @get688() {
  %v = load i32, ptr @g688, align 4
  ret i32 %v
}
define void @set689(i32 %v) {
  store i32 %v, ptr @g689, align 4
  ret void
}
define i32 @get689() {
  %v = load i32, ptr @g689, align 4
  ret i32 %v
}
define void @set690(i32 %v) {
  store i32 %v, ptr @g690, align 4
  ret void
}
define i32 @get690() {
  %v = load i32, ptr @g690, align 4
  ret i32 %v
}
define void @set691(i32 %v) {
  store i32 %v, ptr @g691, align 4
  ret void
}
define i32 @get691() {
  %v = load i32, ptr @g691, align 4
  ret i32 %v
}
define void @set692(i32 %v) {
  store i32 %v, ptr @g692, align 4
  ret void
}
define i32 @get692() {
  %v = load i32, ptr @g692, align 4
  ret i32 %v
}
define void @set693(i32 %v) {
  store i32 %v, ptr @g693, align 4
  ret void
}
define i32 @get693() {
  %v = load i32, ptr @g693, align 4
  ret i32 %v
}
define void @set694(i32 %v) {
  store i32 %v, ptr @g694, align 4
  ret void
}
define i32 @get694() {
  %v = load i32, ptr @g694, align 4
  ret i32 %v
}
define void @set695(i32 %v) {
  store i32 %v, ptr @g695, align 4
  ret void
}
define i32 @get695() {
  %v = load i32, ptr @g695, align 4
  ret i32 %v
}
define void @set696(i32 %v) {
  store i32 %v, ptr @g696, align 4
  ret void
}
define i32 @get696() {
  %v = load i32, ptr @g696, align 4
  ret i32 %v
}
define void @set697(i32 %v) {
  store i32 %v, ptr @g697, align 4
  ret void
}
define i32 @get697() {
  %v = load i32, ptr @g697, align 4
  ret i32 %v
}
define void @set698(i32 %v) {
  store i32 %v, ptr @g698, align 4
  ret void
}
define i32 @get698() {
  %v = load i32, ptr @g698, align 4
  ret i32 %v
}
define void @set699(i32 %v) {
  store i32 %v, ptr @g699, align 4
  ret void
}
define i32 @get699() {
  %v = load i32, ptr @g699, align 4
  ret i32 %v
}
define void @set700(i32 %v) {
  store i32 %v, ptr @g700, align 4
  ret void
}
define i32 @get700() {
  %v = load i32, ptr @g700, align 4
  ret i32 %v
}
define void @set701(i32 %v) {
  store i32 %v, ptr @g701, align 4
  ret void
}
define i32 @get701() {
  %v = load i32, ptr @g701, align 4
  ret i32 %v
}
define void @set702(i32 %v) {
  store i32 %v, ptr @g702, align 4
  ret void
}
define i32 @get702() {
  %v = load i32, ptr @g702, align 4
  ret i32 %v
}
define void @set703(i32 %v) {
  store i32 %v, ptr @g703, align 4
  ret void
}
define i32 @get703() {
  %v = load i32, ptr @g703, align 4
  ret i32 %v
}
define void @set704(i32 %v) {
  store i32 %v, ptr @g704, align 4
  ret void
}
define i32 @get704() {
  %v = load i32, ptr @g704, align 4
  ret i32 %v
}
define void @set705(i32 %v) {
  store i32 %v, ptr @g705, align 4
  ret void
}
define i32 @get705() {
  %v = load i32, ptr @g705, align 4
  ret i32 %v
}
define void @set706(i32 %v) {
  store i32 %v, ptr @g706, align 4
  ret void
}
define i32 @get706() {
  %v = load i32, ptr @g706, align 4
  ret i32 %v
}
define void @set707(i32 %v) {
  store i32 %v, ptr @g707, align 4
  ret void
}
define i32 @get707() {
  %v = load i32, ptr @g707, align 4
  ret i32 %v
}
define void @set708(i32 %v) {
  store i32 %v, ptr @g708, align 4
  ret void
}
define i32 @get708() {
  %v = load i32, ptr @g708, align 4
  ret i32 %v
}
define void @set709(i32 %v) {
  store i32 %v, ptr @g709, align 4
  ret void
}
define i32 @get709() {
  %v = load i32, ptr @g709, align 4
  ret i32 %v
}
define void @set710(i32 %v) {
  store i32 %v, ptr @g710, align 4
  ret void
}
define i32 @get710() {
  %v = load i32, ptr @g710, align 4
  ret i32 %v
}
define void @set711(i32 %v) {
  store i32 %v, ptr @g711, align 4
  ret void
}
define i32 @get711() {
  %v = load i32, ptr @g711, align 4
  ret i32 %v
}
define void @set712(i32 %v) {
  store i32 %v, ptr @g712, align 4
  ret void
}
define i32 @get712() {
  %v = load i32, ptr @g712, align 4
  ret i32 %v
}
define void @set713(i32 %v) {
  store i32 %v, ptr @g713, align 4
  ret void
}
define i32 @get713() {
  %v = load i32, ptr @g713, align 4
  ret i32 %v
}
define void @set714(i32 %v) {
  store i32 %v, ptr @g714, align 4
  ret void
}
define i32 @get714() {
  %v = load i32, ptr @g714, align 4
  ret i32 %v
}
define void @set715(i32 %v) {
  store i32 %v, ptr @g715, align 4
  ret void
}
define i32 @get715() {
  %v = load i32, ptr @g715, align 4
  ret i32 %v
}
define void @set716(i32 %v) {
  store i32 %v, ptr @g716, align 4
  ret void
}
define i32 @get716() {
  %v = load i32, ptr @g716, align 4
  ret i32 %v
}
define void @set717(i32 %v) {
  store i32 %v, ptr @g717, align 4
  ret void
}
define i32 @get717() {
  %v = load i32, ptr @g717, align 4
  ret i32 %v
}
define void @set718(i32 %v) {
  store i32 %v, ptr @g718, align 4
  ret void
}
define i32 @get718() {
  %v = load i32, ptr @g718, align 4
  ret i32 %v
}
define void @set719(i32 %v) {
  store i32 %v, ptr @g719, align 4
  ret void
}
define i32 @get719() {
  %v = load i32, ptr @g719, align 4
  ret i32 %v
}
define void @set720(i32 %v) {
  store i32 %v, ptr @g720, align 4
  ret void
}
define i32 @get720() {
  %v = load i32, ptr @g720, align 4
  ret i32 %v
}
define void @set721(i32 %v) {
  store i32 %v, ptr @g721, align 4
  ret void
}
define i32 @get721() {
  %v = load i32, ptr @g721, align 4
  ret i32 %v
}
define void @set722(i32 %v) {
  store i32 %v, ptr @g722, align 4
  ret void
}
define i32 @get722() {
  %v = load i32, ptr @g722, align 4
  ret i32 %v
}
define void @set723(i32 %v) {
  store i32 %v, ptr @g723, align 4
  ret void
}
define i32 @get723() {
  %v = load i32, ptr @g723, align 4
  ret i32 %v
}
define void @set724(i32 %v) {
  store i32 %v, ptr @g724, align 4
  ret void
}
define i32 @get724() {
  %v = load i32, ptr @g724, align 4
  ret i32 %v
}
define void @set725(i32 %v) {
  store i32 %v, ptr @g725, align 4
  ret void
}
define i32 @get725() {
  %v = load i32, ptr @g725, align 4
  ret i32 %v
}
define void @set726(i32 %v) {
  store i32 %v, ptr @g726, align 4
  ret void
}
define i32 @get726() {
  %v = load i32, ptr @g726, align 4
  ret i32 %v
}
define void @set727(i32 %v) {
  store i32 %v, ptr @g727, align 4
  ret void
}
define i32 @get727() {
  %v = load i32, ptr @g727, align 4
  ret i32 %v
}
define void @set728(i32 %v) {
  store i32 %v, ptr @g728, align 4
  ret void
}
define i32 @get728() {
  %v = load i32, ptr @g728, align 4
  ret i32 %v
}
define void @set729(i32 %v) {
  store i32 %v, ptr @g729, align 4
  ret void
}
define i32 @get729() {
  %v = load i32, ptr @g729, align 4
  ret i32 %v
}
define void @set730(i32 %v) {
  store i32 %v, ptr @g730, align 4
  ret void
}
define i32 @get730() {
  %v = load i32, ptr @g730, align 4
  ret i32 %v
}
define void @set731(i32 %v) {
  store i32 %v, ptr @g731, align 4
  ret void
}
define i32 @get731() {
  %v = load i32, ptr @g731, align 4
  ret i32 %v
}
define void @set732(i32 %v) {
  store i32 %v, ptr @g732, align 4
  ret void
}
define i32 @get732() {
  %v = load i32, ptr @g732, align 4
  ret i32 %v
}
define void @set733(i32 %v) {
  store i32 %v, ptr @g733, align 4
  ret void
}
define i32 @get733() {
  %v = load i32, ptr @g733, align 4
  ret i32 %v
}
define void @set734(i32 %v) {
  store i32 %v, ptr @g734, align 4
  ret void
}
define i32 @get734() {
  %v = load i32, ptr @g734, align 4
  ret i32 %v
}
define void @set735(i32 %v) {
  store i32 %v, ptr @g735, align 4
  ret void
}
define i32 @get735() {
  %v = load i32, ptr @g735, align 4
  ret i32 %v
}
define void @set736(i32 %v) {
  store i32 %v, ptr @g736, align 4
  ret void
}
define i32 @get736() {
  %v = load i32, ptr @g736, align 4
  ret i32 %v
}
define void @set737(i32 %v) {
  store i32 %v, ptr @g737, align 4
  ret void
}
define i32 @get737() {
  %v = load i32, ptr @g737, align 4
  ret i32 %v
}
define void @set738(i32 %v) {
  store i32 %v, ptr @g738, align 4
  ret void
}
define i32 @get738() {
  %v = load i32, ptr @g738, align 4
  ret i32 %v
}
define void @set739(i32 %v) {
  store i32 %v, ptr @g739, align 4
  ret void
}
define i32 @get739() {
  %v = load i32, ptr @g739, align 4
  ret i32 %v
}
define void @set740(i32 %v) {
  store i32 %v, ptr @g740, align 4
  ret void
}
define i32 @get740() {
  %v = load i32, ptr @g740, align 4
  ret i32 %v
}
define void @set741(i32 %v) {
  store i32 %v, ptr @g741, align 4
  ret void
}
define i32 @get741() {
  %v = load i32, ptr @g741, align 4
  ret i32 %v
}
define void @set742(i32 %v) {
  store i32 %v, ptr @g742, align 4
  ret void
}
define i32 @get742() {
  %v = load i32, ptr @g742, align 4
  ret i32 %v
}
define void @set743(i32 %v) {
  store i32 %v, ptr @g743, align 4
  ret void
}
define i32 @get743() {
  %v = load i32, ptr @g743, align 4
  ret i32 %v
}
define void @set744(i32 %v) {
  store i32 %v, ptr @g744, align 4
  ret void
}
define i32 @get744() {
  %v = load i32, ptr @g744, align 4
  ret i32 %v
}
define void @set745(i32 %v) {
  store i32 %v, ptr @g745, align 4
  ret void
}
define i32 @get745() {
  %v = load i32, ptr @g745, align 4
  ret i32 %v
}
define void @set746(i32 %v) {
  store i32 %v, ptr @g746, align 4
  ret void
}
define i32 @get746() {
  %v = load i32, ptr @g746, align 4
  ret i32 %v
}
define void @set747(i32 %v) {
  store i32 %v, ptr @g747, align 4
  ret void
}
define i32 @get747() {
  %v = load i32, ptr @g747, align 4
  ret i32 %v
}
define void @set748(i32 %v) {
  store i32 %v, ptr @g748, align 4
  ret void
}
define i32 @get748() {
  %v = load i32, ptr @g748, align 4
  ret i32 %v
}
define void @set749(i32 %v) {
  store i32 %v, ptr @g749, align 4
  ret void
}
define i32 @get749() {
  %v = load i32, ptr @g749, align 4
  ret i32 %v
}
define void @set750(i32 %v) {
  store i32 %v, ptr @g750, align 4
  ret void
}
define i32 @get750() {
  %v = load i32, ptr @g750, align 4
  ret i32 %v
}
define void @set751(i32 %v) {
  store i32 %v, ptr @g751, align 4
  ret void
}
define i32 @get751() {
  %v = load i32, ptr @g751, align 4
  ret i32 %v
}
define void @set752(i32 %v) {
  store i32 %v, ptr @g752, align 4
  ret void
}
define i32 @get752() {
  %v = load i32, ptr @g752, align 4
  ret i32 %v
}
define void @set753(i32 %v) {
  store i32 %v, ptr @g753, align 4
  ret void
}
define i32 @get753() {
  %v = load i32, ptr @g753, align 4
  ret i32 %v
}
define void @set754(i32 %v) {
  store i32 %v, ptr @g754, align 4
  ret void
}
define i32 @get754() {
  %v = load i32, ptr @g754, align 4
  ret i32 %v
}
define void @set755(i32 %v) {
  store i32 %v, ptr @g755, align 4
  ret void
}
define i32 @get755() {
  %v = load i32, ptr @g755, align 4
  ret i32 %v
}
define void @set756(i32 %v) {
  store i32 %v, ptr @g756, align 4
  ret void
}
define i32 @get756() {
  %v = load i32, ptr @g756, align 4
  ret i32 %v
}
define void @set757(i32 %v) {
  store i32 %v, ptr @g757, align 4
  ret void
}
define i32 @get757() {
  %v = load i32, ptr @g757, align 4
  ret i32 %v
}
define void @set758(i32 %v) {
  store i32 %v, ptr @g758, align 4
  ret void
}
define i32 @get758() {
  %v = load i32, ptr @g758, align 4
  ret i32 %v
}
define void @set759(i32 %v) {
  store i32 %v, ptr @g759, align 4
  ret void
}
define i32 @get759() {
  %v = load i32, ptr @g759, align 4
  ret i32 %v
}
define void @set760(i32 %v) {
  store i32 %v, ptr @g760, align 4
  ret void
}
define i32 @get760() {
  %v = load i32, ptr @g760, align 4
  ret i32 %v
}
define void @set761(i32 %v) {
  store i32 %v, ptr @g761, align 4
  ret void
}
define i32 @get761() {
  %v = load i32, ptr @g761, align 4
  ret i32 %v
}
define void @set762(i32 %v) {
  store i32 %v, ptr @g762, align 4
  ret void
}
define i32 @get762() {
  %v = load i32, ptr @g762, align 4
  ret i32 %v
}
define void @set763(i32 %v) {
  store i32 %v, ptr @g763, align 4
  ret void
}
define i32 @get763() {
  %v = load i32, ptr @g763, align 4
  ret i32 %v
}
define void @set764(i32 %v) {
  store i32 %v, ptr @g764, align 4
  ret void
}
define i32 @get764() {
  %v = load i32, ptr @g764, align 4
  ret i32 %v
}
define void @set765(i32 %v) {
  store i32 %v, ptr @g765, align 4
  ret void
}
define i32 @get765() {
  %v = load i32, ptr @g765, align 4
  ret i32 %v
}
define void @set766(i32 %v) {
  store i32 %v, ptr @g766, align 4
  ret void
}
define i32 @get766() {
  %v = load i32, ptr @g766, align 4
  ret i32 %v
}
define void @set767(i32 %v) {
  store i32 %v, ptr @g767, align 4
  ret void
}
define i32 @get767() {
  %v = load i32, ptr @g767, align 4
  ret i32 %v
}
define void @set768(i32 %v) {
  store i32 %v, ptr @g768, align 4
  ret void
}
define i32 @get768() {
  %v = load i32, ptr @g768, align 4
  ret i32 %v
}
define void @set769(i32 %v) {
  store i32 %v, ptr @g769, align 4
  ret void
}
define i32 @get769() {
  %v = load i32, ptr @g769, align 4
  ret i32 %v
}
define void @set770(i32 %v) {
  store i32 %v, ptr @g770, align 4
  ret void
}
define i32 @get770() {
  %v = load i32, ptr @g770, align 4
  ret i32 %v
}
define void @set771(i32 %v) {
  store i32 %v, ptr @g771, align 4
  ret void
}
define i32 @get771() {
  %v = load i32, ptr @g771, align 4
  ret i32 %v
}
define void @set772(i32 %v) {
  store i32 %v, ptr @g772, align 4
  ret void
}
define i32 @get772() {
  %v = load i32, ptr @g772, align 4
  ret i32 %v
}
define void @set773(i32 %v) {
  store i32 %v, ptr @g773, align 4
  ret void
}
define i32 @get773() {
  %v = load i32, ptr @g773, align 4
  ret i32 %v
}
define void @set774(i32 %v) {
  store i32 %v, ptr @g774, align 4
  ret void
}
define i32 @get774() {
  %v = load i32, ptr @g774, align 4
  ret i32 %v
}
define void @set775(i32 %v) {
  store i32 %v, ptr @g775, align 4
  ret void
}
define i32 @get775() {
  %v = load i32, ptr @g775, align 4
  ret i32 %v
}
define void @set776(i32 %v) {
  store i32 %v, ptr @g776, align 4
  ret void
}
define i32 @get776() {
  %v = load i32, ptr @g776, align 4
  ret i32 %v
}
define void @set777(i32 %v) {
  store i32 %v, ptr @g777, align 4
  ret void
}
define i32 @get777() {
  %v = load i32, ptr @g777, align 4
  ret i32 %v
}
define void @set778(i32 %v) {
  store i32 %v, ptr @g778, align 4
  ret void
}
define i32 @get778() {
  %v = load i32, ptr @g778, align 4
  ret i32 %v
}
define void @set779(i32 %v) {
  store i32 %v, ptr @g779, align 4
  ret void
}
define i32 @get779() {
  %v = load i32, ptr @g779, align 4
  ret i32 %v
}
define void @set780(i32 %v) {
  store i32 %v, ptr @g780, align 4
  ret void
}
define i32 @get780() {
  %v = load i32, ptr @g780, align 4
  ret i32 %v
}
define void @set781(i32 %v) {
  store i32 %v, ptr @g781, align 4
  ret void
}
define i32 @get781() {
  %v = load i32, ptr @g781, align 4
  ret i32 %v
}
define void @set782(i32 %v) {
  store i32 %v, ptr @g782, align 4
  ret void
}
define i32 @get782() {
  %v = load i32, ptr @g782, align 4
  ret i32 %v
}
define void @set783(i32 %v) {
  store i32 %v, ptr @g783, align 4
  ret void
}
define i32 @get783() {
  %v = load i32, ptr @g783, align 4
  ret i32 %v
}
define void @set784(i32 %v) {
  store i32 %v, ptr @g784, align 4
  ret void
}
define i32 @get784() {
  %v = load i32, ptr @g784, align 4
  ret i32 %v
}
define void @set785(i32 %v) {
  store i32 %v, ptr @g785, align 4
  ret void
}
define i32 @get785() {
  %v = load i32, ptr @g785, align 4
  ret i32 %v
}
define void @set786(i32 %v) {
  store i32 %v, ptr @g786, align 4
  ret void
}
define i32 @get786() {
  %v = load i32, ptr @g786, align 4
  ret i32 %v
}
define void @set787(i32 %v) {
  store i32 %v, ptr @g787, align 4
  ret void
}
define i32 @get787() {
  %v = load i32, ptr @g787, align 4
  ret i32 %v
}
define void @set788(i32 %v) {
  store i32 %v, ptr @g788, align 4
  ret void
}
define i32 @get788() {
  %v = load i32, ptr @g788, align 4
  ret i32 %v
}
define void @set789(i32 %v) {
  store i32 %v, ptr @g789, align 4
  ret void
}
define i32 @get789() {
  %v = load i32, ptr @g789, align 4
  ret i32 %v
}
define void @set790(i32 %v) {
  store i32 %v, ptr @g790, align 4
  ret void
}
define i32 @get790() {
  %v = load i32, ptr @g790, align 4
  ret i32 %v
}
define void @set791(i32 %v) {
  store i32 %v, ptr @g791, align 4
  ret void
}
define i32 @get791() {
  %v = load i32, ptr @g791, align 4
  ret i32 %v
}
define void @set792(i32 %v) {
  store i32 %v, ptr @g792, align 4
  ret void
}
define i32 @get792() {
  %v = load i32, ptr @g792, align 4
  ret i32 %v
}
define void @set793(i32 %v) {
  store i32 %v, ptr @g793, align 4
  ret void
}
define i32 @get793() {
  %v = load i32, ptr @g793, align 4
  ret i32 %v
}
define void @set794(i32 %v) {
  store i32 %v, ptr @g794, align 4
  ret void
}
define i32 @get794() {
  %v = load i32, ptr @g794, align 4
  ret i32 %v
}
define void @set795(i32 %v) {
  store i32 %v, ptr @g795, align 4
  ret void
}
define i32 @get795() {
  %v = load i32, ptr @g795, align 4
  ret i32 %v
}
define void @set796(i32 %v) {
  store i32 %v, ptr @g796, align 4
  ret void
}
define i32 @get796() {
  %v = load i32, ptr @g796, align 4
  ret i32 %v
}
define void @set797(i32 %v) {
  store i32 %v, ptr @g797, align 4
  ret void
}
define i32 @get797() {
  %v = load i32, ptr @g797, align 4
  ret i32 %v
}
define void @set798(i32 %v) {
  store i32 %v, ptr @g798, align 4
  ret void
}
define i32 @get798() {
  %v = load i32, ptr @g798, align 4
  ret i32 %v
}
define void @set799(i32 %v) {
  store i32 %v, ptr @g799, align 4
  ret void
}
define i32 @get799() {
  %v = load i32, ptr @g799, align 4
  ret i32 %v
}
define void @set800(i32 %v) {
  store i32 %v, ptr @g800, align 4
  ret void
}
define i32 @get800() {
  %v = load i32, ptr @g800, align 4
  ret i32 %v
}
define void @set801(i32 %v) {
  store i32 %v, ptr @g801, align 4
  ret void
}
define i32 @get801() {
  %v = load i32, ptr @g801, align 4
  ret i32 %v
}
define void @set802(i32 %v) {
  store i32 %v, ptr @g802, align 4
  ret void
}
define i32 @get802() {
  %v = load i32, ptr @g802, align 4
  ret i32 %v
}
define void @set803(i32 %v) {
  store i32 %v, ptr @g803, align 4
  ret void
}
define i32 @get803() {
  %v = load i32, ptr @g803, align 4
  ret i32 %v
}
define void @set804(i32 %v) {
  store i32 %v, ptr @g804, align 4
  ret void
}
define i32 @get804() {
  %v = load i32, ptr @g804, align 4
  ret i32 %v
}
define void @set805(i32 %v) {
  store i32 %v, ptr @g805, align 4
  ret void
}
define i32 @get805() {
  %v = load i32, ptr @g805, align 4
  ret i32 %v
}
define void @set806(i32 %v) {
  store i32 %v, ptr @g806, align 4
  ret void
}
define i32 @get806() {
  %v = load i32, ptr @g806, align 4
  ret i32 %v
}
define void @set807(i32 %v) {
  store i32 %v, ptr @g807, align 4
  ret void
}
define i32 @get807() {
  %v = load i32, ptr @g807, align 4
  ret i32 %v
}
define void @set808(i32 %v) {
  store i32 %v, ptr @g808, align 4
  ret void
}
define i32 @get808() {
  %v = load i32, ptr @g808, align 4
  ret i32 %v
}
define void @set809(i32 %v) {
  store i32 %v, ptr @g809, align 4
  ret void
}
define i32 @get809() {
  %v = load i32, ptr @g809, align 4
  ret i32 %v
}
define void @set810(i32 %v) {
  store i32 %v, ptr @g810, align 4
  ret void
}
define i32 @get810() {
  %v = load i32, ptr @g810, align 4
  ret i32 %v
}
define void @set811(i32 %v) {
  store i32 %v, ptr @g811, align 4
  ret void
}
define i32 @get811() {
  %v = load i32, ptr @g811, align 4
  ret i32 %v
}
define void @set812(i32 %v) {
  store i32 %v, ptr @g812, align 4
  ret void
}
define i32 @get812() {
  %v = load i32, ptr @g812, align 4
  ret i32 %v
}
define void @set813(i32 %v) {
  store i32 %v, ptr @g813, align 4
  ret void
}
define i32 @get813() {
  %v = load i32, ptr @g813, align 4
  ret i32 %v
}
define void @set814(i32 %v) {
  store i32 %v, ptr @g814, align 4
  ret void
}
define i32 @get814() {
  %v = load i32, ptr @g814, align 4
  ret i32 %v
}
define void @set815(i32 %v) {
  store i32 %v, ptr @g815, align 4
  ret void
}
define i32 @get815() {
  %v = load i32, ptr @g815, align 4
  ret i32 %v
}
define void @set816(i32 %v) {
  store i32 %v, ptr @g816, align 4
  ret void
}
define i32 @get816() {
  %v = load i32, ptr @g816, align 4
  ret i32 %v
}
define void @set817(i32 %v) {
  store i32 %v, ptr @g817, align 4
  ret void
}
define i32 @get817() {
  %v = load i32, ptr @g817, align 4
  ret i32 %v
}
define void @set818(i32 %v) {
  store i32 %v, ptr @g818, align 4
  ret void
}
define i32 @get818() {
  %v = load i32, ptr @g818, align 4
  ret i32 %v
}
define void @set819(i32 %v) {
  store i32 %v, ptr @g819, align 4
  ret void
}
define i32 @get819() {
  %v = load i32, ptr @g819, align 4
  ret i32 %v
}
define void @set820(i32 %v) {
  store i32 %v, ptr @g820, align 4
  ret void
}
define i32 @get820() {
  %v = load i32, ptr @g820, align 4
  ret i32 %v
}
define void @set821(i32 %v) {
  store i32 %v, ptr @g821, align 4
  ret void
}
define i32 @get821() {
  %v = load i32, ptr @g821, align 4
  ret i32 %v
}
define void @set822(i32 %v) {
  store i32 %v, ptr @g822, align 4
  ret void
}
define i32 @get822() {
  %v = load i32, ptr @g822, align 4
  ret i32 %v
}
define void @set823(i32 %v) {
  store i32 %v, ptr @g823, align 4
  ret void
}
define i32 @get823() {
  %v = load i32, ptr @g823, align 4
  ret i32 %v
}
define void @set824(i32 %v) {
  store i32 %v, ptr @g824, align 4
  ret void
}
define i32 @get824() {
  %v = load i32, ptr @g824, align 4
  ret i32 %v
}
define void @set825(i32 %v) {
  store i32 %v, ptr @g825, align 4
  ret void
}
define i32 @get825() {
  %v = load i32, ptr @g825, align 4
  ret i32 %v
}
define void @set826(i32 %v) {
  store i32 %v, ptr @g826, align 4
  ret void
}
define i32 @get826() {
  %v = load i32, ptr @g826, align 4
  ret i32 %v
}
define void @set827(i32 %v) {
  store i32 %v, ptr @g827, align 4
  ret void
}
define i32 @get827() {
  %v = load i32, ptr @g827, align 4
  ret i32 %v
}
define void @set828(i32 %v) {
  store i32 %v, ptr @g828, align 4
  ret void
}
define i32 @get828() {
  %v = load i32, ptr @g828, align 4
  ret i32 %v
}
define void @set829(i32 %v) {
  store i32 %v, ptr @g829, align 4
  ret void
}
define i32 @get829() {
  %v = load i32, ptr @g829, align 4
  ret i32 %v
}
define void @set830(i32 %v) {
  store i32 %v, ptr @g830, align 4
  ret void
}
define i32 @get830() {
  %v = load i32, ptr @g830, align 4
  ret i32 %v
}
define void @set831(i32 %v) {
  store i32 %v, ptr @g831, align 4
  ret void
}
define i32 @get831() {
  %v = load i32, ptr @g831, align 4
  ret i32 %v
}
define void @set832(i32 %v) {
  store i32 %v, ptr @g832, align 4
  ret void
}
define i32 @get832() {
  %v = load i32, ptr @g832, align 4
  ret i32 %v
}
define void @set833(i32 %v) {
  store i32 %v, ptr @g833, align 4
  ret void
}
define i32 @get833() {
  %v = load i32, ptr @g833, align 4
  ret i32 %v
}
define void @set834(i32 %v) {
  store i32 %v, ptr @g834, align 4
  ret void
}
define i32 @get834() {
  %v = load i32, ptr @g834, align 4
  ret i32 %v
}
define void @set835(i32 %v) {
  store i32 %v, ptr @g835, align 4
  ret void
}
define i32 @get835() {
  %v = load i32, ptr @g835, align 4
  ret i32 %v
}
define void @set836(i32 %v) {
  store i32 %v, ptr @g836, align 4
  ret void
}
define i32 @get836() {
  %v = load i32, ptr @g836, align 4
  ret i32 %v
}
define void @set837(i32 %v) {
  store i32 %v, ptr @g837, align 4
  ret void
}
define i32 @get837() {
  %v = load i32, ptr @g837, align 4
  ret i32 %v
}
define void @set838(i32 %v) {
  store i32 %v, ptr @g838, align 4
  ret void
}
define i32 @get838() {
  %v = load i32, ptr @g838, align 4
  ret i32 %v
}
define void @set839(i32 %v) {
  store i32 %v, ptr @g839, align 4
  ret void
}
define i32 @get839() {
  %v = load i32, ptr @g839, align 4
  ret i32 %v
}
define void @set840(i32 %v) {
  store i32 %v, ptr @g840, align 4
  ret void
}
define i32 @get840() {
  %v = load i32, ptr @g840, align 4
  ret i32 %v
}
define void @set841(i32 %v) {
  store i32 %v, ptr @g841, align 4
  ret void
}
define i32 @get841() {
  %v = load i32, ptr @g841, align 4
  ret i32 %v
}
define void @set842(i32 %v) {
  store i32 %v, ptr @g842, align 4
  ret void
}
define i32 @get842() {
  %v = load i32, ptr @g842, align 4
  ret i32 %v
}
define void @set843(i32 %v) {
  store i32 %v, ptr @g843, align 4
  ret void
}
define i32 @get843() {
  %v = load i32, ptr @g843, align 4
  ret i32 %v
}
define void @set844(i32 %v) {
  store i32 %v, ptr @g844, align 4
  ret void
}
define i32 @get844() {
  %v = load i32, ptr @g844, align 4
  ret i32 %v
}
define void @set845(i32 %v) {
  store i32 %v, ptr @g845, align 4
  ret void
}
define i32 @get845() {
  %v = load i32, ptr @g845, align 4
  ret i32 %v
}
define void @set846(i32 %v) {
  store i32 %v, ptr @g846, align 4
  ret void
}
define i32 @get846() {
  %v = load i32, ptr @g846, align 4
  ret i32 %v
}
define void @set847(i32 %v) {
  store i32 %v, ptr @g847, align 4
  ret void
}
define i32 @get847() {
  %v = load i32, ptr @g847, align 4
  ret i32 %v
}
define void @set848(i32 %v) {
  store i32 %v, ptr @g848, align 4
  ret void
}
define i32 @get848() {
  %v = load i32, ptr @g848, align 4
  ret i32 %v
}
define void @set849(i32 %v) {
  store i32 %v, ptr @g849, align 4
  ret void
}
define i32 @get849() {
  %v = load i32, ptr @g849, align 4
  ret i32 %v
}
define void @set850(i32 %v) {
  store i32 %v, ptr @g850, align 4
  ret void
}
define i32 @get850() {
  %v = load i32, ptr @g850, align 4
  ret i32 %v
}
define void @set851(i32 %v) {
  store i32 %v, ptr @g851, align 4
  ret void
}
define i32 @get851() {
  %v = load i32, ptr @g851, align 4
  ret i32 %v
}
define void @set852(i32 %v) {
  store i32 %v, ptr @g852, align 4
  ret void
}
define i32 @get852() {
  %v = load i32, ptr @g852, align 4
  ret i32 %v
}
define void @set853(i32 %v) {
  store i32 %v, ptr @g853, align 4
  ret void
}
define i32 @get853() {
  %v = load i32, ptr @g853, align 4
  ret i32 %v
}
define void @set854(i32 %v) {
  store i32 %v, ptr @g854, align 4
  ret void
}
define i32 @get854() {
  %v = load i32, ptr @g854, align 4
  ret i32 %v
}
define void @set855(i32 %v) {
  store i32 %v, ptr @g855, align 4
  ret void
}
define i32 @get855() {
  %v = load i32, ptr @g855, align 4
  ret i32 %v
}
define void @set856(i32 %v) {
  store i32 %v, ptr @g856, align 4
  ret void
}
define i32 @get856() {
  %v = load i32, ptr @g856, align 4
  ret i32 %v
}
define void @set857(i32 %v) {
  store i32 %v, ptr @g857, align 4
  ret void
}
define i32 @get857() {
  %v = load i32, ptr @g857, align 4
  ret i32 %v
}
define void @set858(i32 %v) {
  store i32 %v, ptr @g858, align 4
  ret void
}
define i32 @get858() {
  %v = load i32, ptr @g858, align 4
  ret i32 %v
}
define void @set859(i32 %v) {
  store i32 %v, ptr @g859, align 4
  ret void
}
define i32 @get859() {
  %v = load i32, ptr @g859, align 4
  ret i32 %v
}
define void @set860(i32 %v) {
  store i32 %v, ptr @g860, align 4
  ret void
}
define i32 @get860() {
  %v = load i32, ptr @g860, align 4
  ret i32 %v
}
define void @set861(i32 %v) {
  store i32 %v, ptr @g861, align 4
  ret void
}
define i32 @get861() {
  %v = load i32, ptr @g861, align 4
  ret i32 %v
}
define void @set862(i32 %v) {
  store i32 %v, ptr @g862, align 4
  ret void
}
define i32 @get862() {
  %v = load i32, ptr @g862, align 4
  ret i32 %v
}
define void @set863(i32 %v) {
  store i32 %v, ptr @g863, align 4
  ret void
}
define i32 @get863() {
  %v = load i32, ptr @g863, align 4
  ret i32 %v
}
define void @set864(i32 %v) {
  store i32 %v, ptr @g864, align 4
  ret void
}
define i32 @get864() {
  %v = load i32, ptr @g864, align 4
  ret i32 %v
}
define void @set865(i32 %v) {
  store i32 %v, ptr @g865, align 4
  ret void
}
define i32 @get865() {
  %v = load i32, ptr @g865, align 4
  ret i32 %v
}
define void @set866(i32 %v) {
  store i32 %v, ptr @g866, align 4
  ret void
}
define i32 @get866() {
  %v = load i32, ptr @g866, align 4
  ret i32 %v
}
define void @set867(i32 %v) {
  store i32 %v, ptr @g867, align 4
  ret void
}
define i32 @get867() {
  %v = load i32, ptr @g867, align 4
  ret i32 %v
}
define void @set868(i32 %v) {
  store i32 %v, ptr @g868, align 4
  ret void
}
define i32 @get868() {
  %v = load i32, ptr @g868, align 4
  ret i32 %v
}
define void @set869(i32 %v) {
  store i32 %v, ptr @g869, align 4
  ret void
}
define i32 @get869() {
  %v = load i32, ptr @g869, align 4
  ret i32 %v
}
define void @set870(i32 %v) {
  store i32 %v, ptr @g870, align 4
  ret void
}
define i32 @get870() {
  %v = load i32, ptr @g870, align 4
  ret i32 %v
}
define void @set871(i32 %v) {
  store i32 %v, ptr @g871, align 4
  ret void
}
define i32 @get871() {
  %v = load i32, ptr @g871, align 4
  ret i32 %v
}
define void @set872(i32 %v) {
  store i32 %v, ptr @g872, align 4
  ret void
}
define i32 @get872() {
  %v = load i32, ptr @g872, align 4
  ret i32 %v
}
define void @set873(i32 %v) {
  store i32 %v, ptr @g873, align 4
  ret void
}
define i32 @get873() {
  %v = load i32, ptr @g873, align 4
  ret i32 %v
}
define void @set874(i32 %v) {
  store i32 %v, ptr @g874, align 4
  ret void
}
define i32 @get874() {
  %v = load i32, ptr @g874, align 4
  ret i32 %v
}
define void @set875(i32 %v) {
  store i32 %v, ptr @g875, align 4
  ret void
}
define i32 @get875() {
  %v = load i32, ptr @g875, align 4
  ret i32 %v
}
define void @set876(i32 %v) {
  store i32 %v, ptr @g876, align 4
  ret void
}
define i32 @get876() {
  %v = load i32, ptr @g876, align 4
  ret i32 %v
}
define void @set877(i32 %v) {
  store i32 %v, ptr @g877, align 4
  ret void
}
define i32 @get877() {
  %v = load i32, ptr @g877, align 4
  ret i32 %v
}
define void @set878(i32 %v) {
  store i32 %v, ptr @g878, align 4
  ret void
}
define i32 @get878() {
  %v = load i32, ptr @g878, align 4
  ret i32 %v
}
define void @set879(i32 %v) {
  store i32 %v, ptr @g879, align 4
  ret void
}
define i32 @get879() {
  %v = load i32, ptr @g879, align 4
  ret i32 %v
}
define void @set880(i32 %v) {
  store i32 %v, ptr @g880, align 4
  ret void
}
define i32 @get880() {
  %v = load i32, ptr @g880, align 4
  ret i32 %v
}
define void @set881(i32 %v) {
  store i32 %v, ptr @g881, align 4
  ret void
}
define i32 @get881() {
  %v = load i32, ptr @g881, align 4
  ret i32 %v
}
define void @set882(i32 %v) {
  store i32 %v, ptr @g882, align 4
  ret void
}
define i32 @get882() {
  %v = load i32, ptr @g882, align 4
  ret i32 %v
}
define void @set883(i32 %v) {
  store i32 %v, ptr @g883, align 4
  ret void
}
define i32 @get883() {
  %v = load i32, ptr @g883, align 4
  ret i32 %v
}
define void @set884(i32 %v) {
  store i32 %v, ptr @g884, align 4
  ret void
}
define i32 @get884() {
  %v = load i32, ptr @g884, align 4
  ret i32 %v
}
define void @set885(i32 %v) {
  store i32 %v, ptr @g885, align 4
  ret void
}
define i32 @get885() {
  %v = load i32, ptr @g885, align 4
  ret i32 %v
}
define void @set886(i32 %v) {
  store i32 %v, ptr @g886, align 4
  ret void
}
define i32 @get886() {
  %v = load i32, ptr @g886, align 4
  ret i32 %v
}
define void @set887(i32 %v) {
  store i32 %v, ptr @g887, align 4
  ret void
}
define i32 @get887() {
  %v = load i32, ptr @g887, align 4
  ret i32 %v
}
define void @set888(i32 %v) {
  store i32 %v, ptr @g888, align 4
  ret void
}
define i32 @get888() {
  %v = load i32, ptr @g888, align 4
  ret i32 %v
}
define void @set889(i32 %v) {
  store i32 %v, ptr @g889, align 4
  ret void
}
define i32 @get889() {
  %v = load i32, ptr @g889, align 4
  ret i32 %v
}
define void @set890(i32 %v) {
  store i32 %v, ptr @g890, align 4
  ret void
}
define i32 @get890() {
  %v = load i32, ptr @g890, align 4
  ret i32 %v
}
define void @set891(i32 %v) {
  store i32 %v, ptr @g891, align 4
  ret void
}
define i32 @get891() {
  %v = load i32, ptr @g891, align 4
  ret i32 %v
}
define void @set892(i32 %v) {
  store i32 %v, ptr @g892, align 4
  ret void
}
define i32 @get892() {
  %v = load i32, ptr @g892, align 4
  ret i32 %v
}
define void @set893(i32 %v) {
  store i32 %v, ptr @g893, align 4
  ret void
}
define i32 @get893() {
  %v = load i32, ptr @g893, align 4
  ret i32 %v
}
define void @set894(i32 %v) {
  store i32 %v, ptr @g894, align 4
  ret void
}
define i32 @get894() {
  %v = load i32, ptr @g894, align 4
  ret i32 %v
}
define void @set895(i32 %v) {
  store i32 %v, ptr @g895, align 4
  ret void
}
define i32 @get895() {
  %v = load i32, ptr @g895, align 4
  ret i32 %v
}
define void @set896(i32 %v) {
  store i32 %v, ptr @g896, align 4
  ret void
}
define i32 @get896() {
  %v = load i32, ptr @g896, align 4
  ret i32 %v
}
define void @set897(i32 %v) {
  store i32 %v, ptr @g897, align 4
  ret void
}
define i32 @get897() {
  %v = load i32, ptr @g897, align 4
  ret i32 %v
}
define void @set898(i32 %v) {
  store i32 %v, ptr @g898, align 4
  ret void
}
define i32 @get898() {
  %v = load i32, ptr @g898, align 4
  ret i32 %v
}
define void @set899(i32 %v) {
  store i32 %v, ptr @g899, align 4
  ret void
}
define i32 @get899() {
  %v = load i32, ptr @g899, align 4
  ret i32 %v
}
define void @set900(i32 %v) {
  store i32 %v, ptr @g900, align 4
  ret void
}
define i32 @get900() {
  %v = load i32, ptr @g900, align 4
  ret i32 %v
}
define void @set901(i32 %v) {
  store i32 %v, ptr @g901, align 4
  ret void
}
define i32 @get901() {
  %v = load i32, ptr @g901, align 4
  ret i32 %v
}
define void @set902(i32 %v) {
  store i32 %v, ptr @g902, align 4
  ret void
}
define i32 @get902() {
  %v = load i32, ptr @g902, align 4
  ret i32 %v
}
define void @set903(i32 %v) {
  store i32 %v, ptr @g903, align 4
  ret void
}
define i32 @get903() {
  %v = load i32, ptr @g903, align 4
  ret i32 %v
}
define void @set904(i32 %v) {
  store i32 %v, ptr @g904, align 4
  ret void
}
define i32 @get904() {
  %v = load i32, ptr @g904, align 4
  ret i32 %v
}
define void @set905(i32 %v) {
  store i32 %v, ptr @g905, align 4
  ret void
}
define i32 @get905() {
  %v = load i32, ptr @g905, align 4
  ret i32 %v
}
define void @set906(i32 %v) {
  store i32 %v, ptr @g906, align 4
  ret void
}
define i32 @get906() {
  %v = load i32, ptr @g906, align 4
  ret i32 %v
}
define void @set907(i32 %v) {
  store i32 %v, ptr @g907, align 4
  ret void
}
define i32 @get907() {
  %v = load i32, ptr @g907, align 4
  ret i32 %v
}
define void @set908(i32 %v) {
  store i32 %v, ptr @g908, align 4
  ret void
}
define i32 @get908() {
  %v = load i32, ptr @g908, align 4
  ret i32 %v
}
define void @set909(i32 %v) {
  store i32 %v, ptr @g909, align 4
  ret void
}
define i32 @get909() {
  %v = load i32, ptr @g909, align 4
  ret i32 %v
}
define void @set910(i32 %v) {
  store i32 %v, ptr @g910, align 4
  ret void
}
define i32 @get910() {
  %v = load i32, ptr @g910, align 4
  ret i32 %v
}
define void @set911(i32 %v) {
  store i32 %v, ptr @g911, align 4
  ret void
}
define i32 @get911() {
  %v = load i32, ptr @g911, align 4
  ret i32 %v
}
define void @set912(i32 %v) {
  store i32 %v, ptr @g912, align 4
  ret void
}
define i32 @get912() {
  %v = load i32, ptr @g912, align 4
  ret i32 %v
}
define void @set913(i32 %v) {
  store i32 %v, ptr @g913, align 4
  ret void
}
define i32 @get913() {
  %v = load i32, ptr @g913, align 4
  ret i32 %v
}
define void @set914(i32 %v) {
  store i32 %v, ptr @g914, align 4
  ret void
}
define i32 @get914() {
  %v = load i32, ptr @g914, align 4
  ret i32 %v
}
define void @set915(i32 %v) {
  store i32 %v, ptr @g915, align 4
  ret void
}
define i32 @get915() {
  %v = load i32, ptr @g915, align 4
  ret i32 %v
}
define void @set916(i32 %v) {
  store i32 %v, ptr @g916, align 4
  ret void
}
define i32 @get916() {
  %v = load i32, ptr @g916, align 4
  ret i32 %v
}
define void @set917(i32 %v) {
  store i32 %v, ptr @g917, align 4
  ret void
}
define i32 @get917() {
  %v = load i32, ptr @g917, align 4
  ret i32 %v
}
define void @set918(i32 %v) {
  store i32 %v, ptr @g918, align 4
  ret void
}
define i32 @get918() {
  %v = load i32, ptr @g918, align 4
  ret i32 %v
}
define void @set919(i32 %v) {
  store i32 %v, ptr @g919, align 4
  ret void
}
define i32 @get919() {
  %v = load i32, ptr @g919, align 4
  ret i32 %v
}
define void @set920(i32 %v) {
  store i32 %v, ptr @g920, align 4
  ret void
}
define i32 @get920() {
  %v = load i32, ptr @g920, align 4
  ret i32 %v
}
define void @set921(i32 %v) {
  store i32 %v, ptr @g921, align 4
  ret void
}
define i32 @get921() {
  %v = load i32, ptr @g921, align 4
  ret i32 %v
}
define void @set922(i32 %v) {
  store i32 %v, ptr @g922, align 4
  ret void
}
define i32 @get922() {
  %v = load i32, ptr @g922, align 4
  ret i32 %v
}
define void @set923(i32 %v) {
  store i32 %v, ptr @g923, align 4
  ret void
}
define i32 @get923() {
  %v = load i32, ptr @g923, align 4
  ret i32 %v
}
define void @set924(i32 %v) {
  store i32 %v, ptr @g924, align 4
  ret void
}
define i32 @get924() {
  %v = load i32, ptr @g924, align 4
  ret i32 %v
}
define void @set925(i32 %v) {
  store i32 %v, ptr @g925, align 4
  ret void
}
define i32 @get925() {
  %v = load i32, ptr @g925, align 4
  ret i32 %v
}
define void @set926(i32 %v) {
  store i32 %v, ptr @g926, align 4
  ret void
}
define i32 @get926() {
  %v = load i32, ptr @g926, align 4
  ret i32 %v
}
define void @set927(i32 %v) {
  store i32 %v, ptr @g927, align 4
  ret void
}
define i32 @get927() {
  %v = load i32, ptr @g927, align 4
  ret i32 %v
}
define void @set928(i32 %v) {
  store i32 %v, ptr @g928, align 4
  ret void
}
define i32 @get928() {
  %v = load i32, ptr @g928, align 4
  ret i32 %v
}
define void @set929(i32 %v) {
  store i32 %v, ptr @g929, align 4
  ret void
}
define i32 @get929() {
  %v = load i32, ptr @g929, align 4
  ret i32 %v
}
define void @set930(i32 %v) {
  store i32 %v, ptr @g930, align 4
  ret void
}
define i32 @get930() {
  %v = load i32, ptr @g930, align 4
  ret i32 %v
}
define void @set931(i32 %v) {
  store i32 %v, ptr @g931, align 4
  ret void
}
define i32 @get931() {
  %v = load i32, ptr @g931, align 4
  ret i32 %v
}
define void @set932(i32 %v) {
  store i32 %v, ptr @g932, align 4
  ret void
}
define i32 @get932() {
  %v = load i32, ptr @g932, align 4
  ret i32 %v
}
define void @set933(i32 %v) {
  store i32 %v, ptr @g933, align 4
  ret void
}
define i32 @get933() {
  %v = load i32, ptr @g933, align 4
  ret i32 %v
}
define void @set934(i32 %v) {
  store i32 %v, ptr @g934, align 4
  ret void
}
define i32 @get934() {
  %v = load i32, ptr @g934, align 4
  ret i32 %v
}
define void @set935(i32 %v) {
  store i32 %v, ptr @g935, align 4
  ret void
}
define i32 @get935() {
  %v = load i32, ptr @g935, align 4
  ret i32 %v
}
define void @set936(i32 %v) {
  store i32 %v, ptr @g936, align 4
  ret void
}
define i32 @get936() {
  %v = load i32, ptr @g936, align 4
  ret i32 %v
}
define void @set937(i32 %v) {
  store i32 %v, ptr @g937, align 4
  ret void
}
define i32 @get937() {
  %v = load i32, ptr @g937, align 4
  ret i32 %v
}
define void @set938(i32 %v) {
  store i32 %v, ptr @g938, align 4
  ret void
}
define i32 @get938() {
  %v = load i32, ptr @g938, align 4
  ret i32 %v
}
define void @set939(i32 %v) {
  store i32 %v, ptr @g939, align 4
  ret void
}
define i32 @get939() {
  %v = load i32, ptr @g939, align 4
  ret i32 %v
}
define void @set940(i32 %v) {
  store i32 %v, ptr @g940, align 4
  ret void
}
define i32 @get940() {
  %v = load i32, ptr @g940, align 4
  ret i32 %v
}
define void @set941(i32 %v) {
  store i32 %v, ptr @g941, align 4
  ret void
}
define i32 @get941() {
  %v = load i32, ptr @g941, align 4
  ret i32 %v
}
define void @set942(i32 %v) {
  store i32 %v, ptr @g942, align 4
  ret void
}
define i32 @get942() {
  %v = load i32, ptr @g942, align 4
  ret i32 %v
}
define void @set943(i32 %v) {
  store i32 %v, ptr @g943, align 4
  ret void
}
define i32 @get943() {
  %v = load i32, ptr @g943, align 4
  ret i32 %v
}
define void @set944(i32 %v) {
  store i32 %v, ptr @g944, align 4
  ret void
}
define i32 @get944() {
  %v = load i32, ptr @g944, align 4
  ret i32 %v
}
define void @set945(i32 %v) {
  store i32 %v, ptr @g945, align 4
  ret void
}
define i32 @get945() {
  %v = load i32, ptr @g945, align 4
  ret i32 %v
}
define void @set946(i32 %v) {
  store i32 %v, ptr @g946, align 4
  ret void
}
define i32 @get946() {
  %v = load i32, ptr @g946, align 4
  ret i32 %v
}
define void @set947(i32 %v) {
  store i32 %v, ptr @g947, align 4
  ret void
}
define i32 @get947() {
  %v = load i32, ptr @g947, align 4
  ret i32 %v
}
define void @set948(i32 %v) {
  store i32 %v, ptr @g948, align 4
  ret void
}
define i32 @get948() {
  %v = load i32, ptr @g948, align 4
  ret i32 %v
}
define void @set949(i32 %v) {
  store i32 %v, ptr @g949, align 4
  ret void
}
define i32 @get949() {
  %v = load i32, ptr @g949, align 4
  ret i32 %v
}
define void @set950(i32 %v) {
  store i32 %v, ptr @g950, align 4
  ret void
}
define i32 @get950() {
  %v = load i32, ptr @g950, align 4
  ret i32 %v
}
define void @set951(i32 %v) {
  store i32 %v, ptr @g951, align 4
  ret void
}
define i32 @get951() {
  %v = load i32, ptr @g951, align 4
  ret i32 %v
}
define void @set952(i32 %v) {
  store i32 %v, ptr @g952, align 4
  ret void
}
define i32 @get952() {
  %v = load i32, ptr @g952, align 4
  ret i32 %v
}
define void @set953(i32 %v) {
  store i32 %v, ptr @g953, align 4
  ret void
}
define i32 @get953() {
  %v = load i32, ptr @g953, align 4
  ret i32 %v
}
define void @set954(i32 %v) {
  store i32 %v, ptr @g954, align 4
  ret void
}
define i32 @get954() {
  %v = load i32, ptr @g954, align 4
  ret i32 %v
}
define void @set955(i32 %v) {
  store i32 %v, ptr @g955, align 4
  ret void
}
define i32 @get955() {
  %v = load i32, ptr @g955, align 4
  ret i32 %v
}
define void @set956(i32 %v) {
  store i32 %v, ptr @g956, align 4
  ret void
}
define i32 @get956() {
  %v = load i32, ptr @g956, align 4
  ret i32 %v
}
define void @set957(i32 %v) {
  store i32 %v, ptr @g957, align 4
  ret void
}
define i32 @get957() {
  %v = load i32, ptr @g957, align 4
  ret i32 %v
}
define void @set958(i32 %v) {
  store i32 %v, ptr @g958, align 4
  ret void
}
define i32 @get958() {
  %v = load i32, ptr @g958, align 4
  ret i32 %v
}
define void @set959(i32 %v) {
  store i32 %v, ptr @g959, align 4
  ret void
}
define i32 @get959() {
  %v = load i32, ptr @g959, align 4
  ret i32 %v
}
define void @set960(i32 %v) {
  store i32 %v, ptr @g960, align 4
  ret void
}
define i32 @get960() {
  %v = load i32, ptr @g960, align 4
  ret i32 %v
}
define void @set961(i32 %v) {
  store i32 %v, ptr @g961, align 4
  ret void
}
define i32 @get961() {
  %v = load i32, ptr @g961, align 4
  ret i32 %v
}
define void @set962(i32 %v) {
  store i32 %v, ptr @g962, align 4
  ret void
}
define i32 @get962() {
  %v = load i32, ptr @g962, align 4
  ret i32 %v
}
define void @set963(i32 %v) {
  store i32 %v, ptr @g963, align 4
  ret void
}
define i32 @get963() {
  %v = load i32, ptr @g963, align 4
  ret i32 %v
}
define void @set964(i32 %v) {
  store i32 %v, ptr @g964, align 4
  ret void
}
define i32 @get964() {
  %v = load i32, ptr @g964, align 4
  ret i32 %v
}
define void @set965(i32 %v) {
  store i32 %v, ptr @g965, align 4
  ret void
}
define i32 @get965() {
  %v = load i32, ptr @g965, align 4
  ret i32 %v
}
define void @set966(i32 %v) {
  store i32 %v, ptr @g966, align 4
  ret void
}
define i32 @get966() {
  %v = load i32, ptr @g966, align 4
  ret i32 %v
}
define void @set967(i32 %v) {
  store i32 %v, ptr @g967, align 4
  ret void
}
define i32 @get967() {
  %v = load i32, ptr @g967, align 4
  ret i32 %v
}
define void @set968(i32 %v) {
  store i32 %v, ptr @g968, align 4
  ret void
}
define i32 @get968() {
  %v = load i32, ptr @g968, align 4
  ret i32 %v
}
define void @set969(i32 %v) {
  store i32 %v, ptr @g969, align 4
  ret void
}
define i32 @get969() {
  %v = load i32, ptr @g969, align 4
  ret i32 %v
}
define void @set970(i32 %v) {
  store i32 %v, ptr @g970, align 4
  ret void
}
define i32 @get970() {
  %v = load i32, ptr @g970, align 4
  ret i32 %v
}
define void @set971(i32 %v) {
  store i32 %v, ptr @g971, align 4
  ret void
}
define i32 @get971() {
  %v = load i32, ptr @g971, align 4
  ret i32 %v
}
define void @set972(i32 %v) {
  store i32 %v, ptr @g972, align 4
  ret void
}
define i32 @get972() {
  %v = load i32, ptr @g972, align 4
  ret i32 %v
}
define void @set973(i32 %v) {
  store i32 %v, ptr @g973, align 4
  ret void
}
define i32 @get973() {
  %v = load i32, ptr @g973, align 4
  ret i32 %v
}
define void @set974(i32 %v) {
  store i32 %v, ptr @g974, align 4
  ret void
}
define i32 @get974() {
  %v = load i32, ptr @g974, align 4
  ret i32 %v
}
define void @set975(i32 %v) {
  store i32 %v, ptr @g975, align 4
  ret void
}
define i32 @get975() {
  %v = load i32, ptr @g975, align 4
  ret i32 %v
}
define void @set976(i32 %v) {
  store i32 %v, ptr @g976, align 4
  ret void
}
define i32 @get976() {
  %v = load i32, ptr @g976, align 4
  ret i32 %v
}
define void @set977(i32 %v) {
  store i32 %v, ptr @g977, align 4
  ret void
}
define i32 @get977() {
  %v = load i32, ptr @g977, align 4
  ret i32 %v
}
define void @set978(i32 %v) {
  store i32 %v, ptr @g978, align 4
  ret void
}
define i32 @get978() {
  %v = load i32, ptr @g978, align 4
  ret i32 %v
}
define void @set979(i32 %v) {
  store i32 %v, ptr @g979, align 4
  ret void
}
define i32 @get979() {
  %v = load i32, ptr @g979, align 4
  ret i32 %v
}
define void @set980(i32 %v) {
  store i32 %v, ptr @g980, align 4
  ret void
}
define i32 @get980() {
  %v = load i32, ptr @g980, align 4
  ret i32 %v
}
define void @set981(i32 %v) {
  store i32 %v, ptr @g981, align 4
  ret void
}
define i32 @get981() {
  %v = load i32, ptr @g981, align 4
  ret i32 %v
}
define void @set982(i32 %v) {
  store i32 %v, ptr @g982, align 4
  ret void
}
define i32 @get982() {
  %v = load i32, ptr @g982, align 4
  ret i32 %v
}
define void @set983(i32 %v) {
  store i32 %v, ptr @g983, align 4
  ret void
}
define i32 @get983() {
  %v = load i32, ptr @g983, align 4
  ret i32 %v
}
define void @set984(i32 %v) {
  store i32 %v, ptr @g984, align 4
  ret void
}
define i32 @get984() {
  %v = load i32, ptr @g984, align 4
  ret i32 %v
}
define void @set985(i32 %v) {
  store i32 %v, ptr @g985, align 4
  ret void
}
define i32 @get985() {
  %v = load i32, ptr @g985, align 4
  ret i32 %v
}
define void @set986(i32 %v) {
  store i32 %v, ptr @g986, align 4
  ret void
}
define i32 @get986() {
  %v = load i32, ptr @g986, align 4
  ret i32 %v
}
define void @set987(i32 %v) {
  store i32 %v, ptr @g987, align 4
  ret void
}
define i32 @get987() {
  %v = load i32, ptr @g987, align 4
  ret i32 %v
}
define void @set988(i32 %v) {
  store i32 %v, ptr @g988, align 4
  ret void
}
define i32 @get988() {
  %v = load i32, ptr @g988, align 4
  ret i32 %v
}
define void @set989(i32 %v) {
  store i32 %v, ptr @g989, align 4
  ret void
}
define i32 @get989() {
  %v = load i32, ptr @g989, align 4
  ret i32 %v
}
define void @set990(i32 %v) {
  store i32 %v, ptr @g990, align 4
  ret void
}
define i32 @get990() {
  %v = load i32, ptr @g990, align 4
  ret i32 %v
}
define void @set991(i32 %v) {
  store i32 %v, ptr @g991, align 4
  ret void
}
define i32 @get991() {
  %v = load i32, ptr @g991, align 4
  ret i32 %v
}
define void @set992(i32 %v) {
  store i32 %v, ptr @g992, align 4
  ret void
}
define i32 @get992() {
  %v = load i32, ptr @g992, align 4
  ret i32 %v
}
define void @set993(i32 %v) {
  store i32 %v, ptr @g993, align 4
  ret void
}
define i32 @get993() {
  %v = load i32, ptr @g993, align 4
  ret i32 %v
}
define void @set994(i32 %v) {
  store i32 %v, ptr @g994, align 4
  ret void
}
define i32 @get994() {
  %v = load i32, ptr @g994, align 4
  ret i32 %v
}
define void @set995(i32 %v) {
  store i32 %v, ptr @g995, align 4
  ret void
}
define i32 @get995() {
  %v = load i32, ptr @g995, align 4
  ret i32 %v
}
define void @set996(i32 %v) {
  store i32 %v, ptr @g996, align 4
  ret void
}
define i32 @get996() {
  %v = load i32, ptr @g996, align 4
  ret i32 %v
}
define void @set997(i32 %v) {
  store i32 %v, ptr @g997, align 4
  ret void
}
define i32 @get997() {
  %v = load i32, ptr @g997, align 4
  ret i32 %v
}
define void @set998(i32 %v) {
  store i32 %v, ptr @g998, align 4
  ret void
}
define i32 @get998() {
  %v = load i32, ptr @g998, align 4
  ret i32 %v
}
define void @set999(i32 %v) {
  store i32 %v, ptr @g999, align 4
  ret void
}
define i32 @get999() {
  %v = load i32, ptr @g999, align 4
  ret i32 %v
}
define void @set1000(i32 %v) {
  store i32 %v, ptr @g1000, align 4
  ret void
}
define i32 @get1000() {
  %v = load i32, ptr @g1000, align 4
  ret i32 %v
}
define void @set1001(i32 %v) {
  store i32 %v, ptr @g1001, align 4
  ret void
}
define i32 @get1001() {
  %v = load i32, ptr @g1001, align 4
  ret i32 %v
}
define void @set1002(i32 %v) {
  store i32 %v, ptr @g1002, align 4
  ret void
}
define i32 @get1002() {
  %v = load i32, ptr @g1002, align 4
  ret i32 %v
}
define void @set1003(i32 %v) {
  store i32 %v, ptr @g1003, align 4
  ret void
}
define i32 @get1003() {
  %v = load i32, ptr @g1003, align 4
  ret i32 %v
}
define void @set1004(i32 %v) {
  store i32 %v, ptr @g1004, align 4
  ret void
}
define i32 @get1004() {
  %v = load i32, ptr @g1004, align 4
  ret i32 %v
}
define void @set1005(i32 %v) {
  store i32 %v, ptr @g1005, align 4
  ret void
}
define i32 @get1005() {
  %v = load i32, ptr @g1005, align 4
  ret i32 %v
}
define void @set1006(i32 %v) {
  store i32 %v, ptr @g1006, align 4
  ret void
}
define i32 @get1006() {
  %v = load i32, ptr @g1006, align 4
  ret i32 %v
}
define void @set1007(i32 %v) {
  store i32 %v, ptr @g1007, align 4
  ret void
}
define i32 @get1007() {
  %v = load i32, ptr @g1007, align 4
  ret i32 %v
}
define void @set1008(i32 %v) {
  store i32 %v, ptr @g1008, align 4
  ret void
}
define i32 @get1008() {
  %v = load i32, ptr @g1008, align 4
  ret i32 %v
}
define void @set1009(i32 %v) {
  store i32 %v, ptr @g1009, align 4
  ret void
}
define i32 @get1009() {
  %v = load i32, ptr @g1009, align 4
  ret i32 %v
}
define void @set1010(i32 %v) {
  store i32 %v, ptr @g1010, align 4
  ret void
}
define i32 @get1010() {
  %v = load i32, ptr @g1010, align 4
  ret i32 %v
}
define void @set1011(i32 %v) {
  store i32 %v, ptr @g1011, align 4
  ret void
}
define i32 @get1011() {
  %v = load i32, ptr @g1011, align 4
  ret i32 %v
}
define void @set1012(i32 %v) {
  store i32 %v, ptr @g1012, align 4
  ret void
}
define i32 @get1012() {
  %v = load i32, ptr @g1012, align 4
  ret i32 %v
}
define void @set1013(i32 %v) {
  store i32 %v, ptr @g1013, align 4
  ret void
}
define i32 @get1013() {
  %v = load i32, ptr @g1013, align 4
  ret i32 %v
}
define void @set1014(i32 %v) {
  store i32 %v, ptr @g1014, align 4
  ret void
}
define i32 @get1014() {
  %v = load i32, ptr @g1014, align 4
  ret i32 %v
}
define void @set1015(i32 %v) {
  store i32 %v, ptr @g1015, align 4
  ret void
}
define i32 @get1015() {
  %v = load i32, ptr @g1015, align 4
  ret i32 %v
}
define void @set1016(i32 %v) {
  store i32 %v, ptr @g1016, align 4
  ret void
}
define i32 @get1016() {
  %v = load i32, ptr @g1016, align 4
  ret i32 %v
}
define void @set1017(i32 %v) {
  store i32 %v, ptr @g1017, align 4
  ret void
}
define i32 @get1017() {
  %v = load i32, ptr @g1017, align 4
  ret i32 %v
}
define void @set1018(i32 %v) {
  store i32 %v, ptr @g1018, align 4
  ret void
}
define i32 @get1018() {
  %v = load i32, ptr @g1018, align 4
  ret i32 %v
}
define void @set1019(i32 %v) {
  store i32 %v, ptr @g1019, align 4
  ret void
}
define i32 @get1019() {
  %v = load i32, ptr @g1019, align 4
  ret i32 %v
}
define void @set1020(i32 %v) {
  store i32 %v, ptr @g1020, align 4
  ret void
}
define i32 @get1020() {
  %v = load i32, ptr @g1020, align 4
  ret i32 %v
}
define void @set1021(i32 %v) {
  store i32 %v, ptr @g1021, align 4
  ret void
}
define i32 @get1021() {
  %v = load i32, ptr @g1021, align 4
  ret i32 %v
}
define void @set1022(i32 %v) {
  store i32 %v, ptr @g1022, align 4
  ret void
}
define i32 @get1022() {
  %v = load i32, ptr @g1022, align 4
  ret i32 %v
}
define void @set1023(i32 %v) {
  store i32 %v, ptr @g1023, align 4
  ret void
}
define i32 @get1023() {
  %v = load i32, ptr @g1023, align 4
  ret i32 %v
}
define void @set1024(i32 %v) {
  store i32 %v, ptr @g1024, align 4
  ret void
}
define i32 @get1024() {
  %v = load i32, ptr @g1024, align 4
  ret i32 %v
}
define void @set1025(i32 %v) {
  store i32 %v, ptr @g1025, align 4
  ret void
}
define i32 @get1025() {
  %v = load i32, ptr @g1025, align 4
  ret i32 %v
}
define void @set1026(i32 %v) {
  store i32 %v, ptr @g1026, align 4
  ret void
}
define i32 @get1026() {
  %v = load i32, ptr @g1026, align 4
  ret i32 %v
}
define void @set1027(i32 %v) {
  store i32 %v, ptr @g1027, align 4
  ret void
}
define i32 @get1027() {
  %v = load i32, ptr @g1027, align 4
  ret i32 %v
}
define void @set1028(i32 %v) {
  store i32 %v, ptr @g1028, align 4
  ret void
}
define i32 @get1028() {
  %v = load i32, ptr @g1028, align 4
  ret i32 %v
}
define void @set1029(i32 %v) {
  store i32 %v, ptr @g1029, align 4
  ret void
}
define i32 @get1029() {
  %v = load i32, ptr @g1029, align 4
  ret i32 %v
}
define void @set1030(i32 %v) {
  store i32 %v, ptr @g1030, align 4
  ret void
}
define i32 @get1030() {
  %v = load i32, ptr @g1030, align 4
  ret i32 %v
}
define void @set1031(i32 %v) {
  store i32 %v, ptr @g1031, align 4
  ret void
}
define i32 @get1031() {
  %v = load i32, ptr @g1031, align 4
  ret i32 %v
}
define void @set1032(i32 %v) {
  store i32 %v, ptr @g1032, align 4
  ret void
}
define i32 @get1032() {
  %v = load i32, ptr @g1032, align 4
  ret i32 %v
}
define void @set1033(i32 %v) {
  store i32 %v, ptr @g1033, align 4
  ret void
}
define i32 @get1033() {
  %v = load i32, ptr @g1033, align 4
  ret i32 %v
}
define void @set1034(i32 %v) {
  store i32 %v, ptr @g1034, align 4
  ret void
}
define i32 @get1034() {
  %v = load i32, ptr @g1034, align 4
  ret i32 %v
}
define void @set1035(i32 %v) {
  store i32 %v, ptr @g1035, align 4
  ret void
}
define i32 @get1035() {
  %v = load i32, ptr @g1035, align 4
  ret i32 %v
}
define void @set1036(i32 %v) {
  store i32 %v, ptr @g1036, align 4
  ret void
}
define i32 @get1036() {
  %v = load i32, ptr @g1036, align 4
  ret i32 %v
}
define void @set1037(i32 %v) {
  store i32 %v, ptr @g1037, align 4
  ret void
}
define i32 @get1037() {
  %v = load i32, ptr @g1037, align 4
  ret i32 %v
}
define void @set1038(i32 %v) {
  store i32 %v, ptr @g1038, align 4
  ret void
}
define i32 @get1038() {
  %v = load i32, ptr @g1038, align 4
  ret i32 %v
}
define void @set1039(i32 %v) {
  store i32 %v, ptr @g1039, align 4
  ret void
}
define i32 @get1039() {
  %v = load i32, ptr @g1039, align 4
  ret i32 %v
}
define void @set1040(i32 %v) {
  store i32 %v, ptr @g1040, align 4
  ret void
}
define i32 @get1040() {
  %v = load i32, ptr @g1040, align 4
  ret i32 %v
}
define void @set1041(i32 %v) {
  store i32 %v, ptr @g1041, align 4
  ret void
}
define i32 @get1041() {
  %v = load i32, ptr @g1041, align 4
  ret i32 %v
}
define void @set1042(i32 %v) {
  store i32 %v, ptr @g1042, align 4
  ret void
}
define i32 @get1042() {
  %v = load i32, ptr @g1042, align 4
  ret i32 %v
}
define void @set1043(i32 %v) {
  store i32 %v, ptr @g1043, align 4
  ret void
}
define i32 @get1043() {
  %v = load i32, ptr @g1043, align 4
  ret i32 %v
}
define void @set1044(i32 %v) {
  store i32 %v, ptr @g1044, align 4
  ret void
}
define i32 @get1044() {
  %v = load i32, ptr @g1044, align 4
  ret i32 %v
}
define void @set1045(i32 %v) {
  store i32 %v, ptr @g1045, align 4
  ret void
}
define i32 @get1045() {
  %v = load i32, ptr @g1045, align 4
  ret i32 %v
}
define void @set1046(i32 %v) {
  store i32 %v, ptr @g1046, align 4
  ret void
}
define i32 @get1046() {
  %v = load i32, ptr @g1046, align 4
  ret i32 %v
}
define void @set1047(i32 %v) {
  store i32 %v, ptr @g1047, align 4
  ret void
}
define i32 @get1047() {
  %v = load i32, ptr @g1047, align 4
  ret i32 %v
}
define void @set1048(i32 %v) {
  store i32 %v, ptr @g1048, align 4
  ret void
}
define i32 @get1048() {
  %v = load i32, ptr @g1048, align 4
  ret i32 %v
}
define void @set1049(i32 %v) {
  store i32 %v, ptr @g1049, align 4
  ret void
}
define i32 @get1049() {
  %v = load i32, ptr @g1049, align 4
  ret i32 %v
}
define void @set1050(i32 %v) {
  store i32 %v, ptr @g1050, align 4
  ret void
}
define i32 @get1050() {
  %v = load i32, ptr @g1050, align 4
  ret i32 %v
}
define void @set1051(i32 %v) {
  store i32 %v, ptr @g1051, align 4
  ret void
}
define i32 @get1051() {
  %v = load i32, ptr @g1051, align 4
  ret i32 %v
}
define void @set1052(i32 %v) {
  store i32 %v, ptr @g1052, align 4
  ret void
}
define i32 @get1052() {
  %v = load i32, ptr @g1052, align 4
  ret i32 %v
}
define void @set1053(i32 %v) {
  store i32 %v, ptr @g1053, align 4
  ret void
}
define i32 @get1053() {
  %v = load i32, ptr @g1053, align 4
  ret i32 %v
}
define void @set1054(i32 %v) {
  store i32 %v, ptr @g1054, align 4
  ret void
}
define i32 @get1054() {
  %v = load i32, ptr @g1054, align 4
  ret i32 %v
}
define void @set1055(i32 %v) {
  store i32 %v, ptr @g1055, align 4
  ret void
}
define i32 @get1055() {
  %v = load i32, ptr @g1055, align 4
  ret i32 %v
}
define void @set1056(i32 %v) {
  store i32 %v, ptr @g1056, align 4
  ret void
}
define i32 @get1056() {
  %v = load i32, ptr @g1056, align 4
  ret i32 %v
}
define void @set1057(i32 %v) {
  store i32 %v, ptr @g1057, align 4
  ret void
}
define i32 @get1057() {
  %v = load i32, ptr @g1057, align 4
  ret i32 %v
}
define void @set1058(i32 %v) {
  store i32 %v, ptr @g1058, align 4
  ret void
}
define i32 @get1058() {
  %v = load i32, ptr @g1058, align 4
  ret i32 %v
}
define void @set1059(i32 %v) {
  store i32 %v, ptr @g1059, align 4
  ret void
}
define i32 @get1059() {
  %v = load i32, ptr @g1059, align 4
  ret i32 %v
}
define void @set1060(i32 %v) {
  store i32 %v, ptr @g1060, align 4
  ret void
}
define i32 @get1060() {
  %v = load i32, ptr @g1060, align 4
  ret i32 %v
}
define void @set1061(i32 %v) {
  store i32 %v, ptr @g1061, align 4
  ret void
}
define i32 @get1061() {
  %v = load i32, ptr @g1061, align 4
  ret i32 %v
}
define void @set1062(i32 %v) {
  store i32 %v, ptr @g1062, align 4
  ret void
}
define i32 @get1062() {
  %v = load i32, ptr @g1062, align 4
  ret i32 %v
}
define void @set1063(i32 %v) {
  store i32 %v, ptr @g1063, align 4
  ret void
}
define i32 @get1063() {
  %v = load i32, ptr @g1063, align 4
  ret i32 %v
}
define void @set1064(i32 %v) {
  store i32 %v, ptr @g1064, align 4
  ret void
}
define i32 @get1064() {
  %v = load i32, ptr @g1064, align 4
  ret i32 %v
}
define void @set1065(i32 %v) {
  store i32 %v, ptr @g1065, align 4
  ret void
}
define i32 @get1065() {
  %v = load i32, ptr @g1065, align 4
  ret i32 %v
}
define void @set1066(i32 %v) {
  store i32 %v, ptr @g1066, align 4
  ret void
}
define i32 @get1066() {
  %v = load i32, ptr @g1066, align 4
  ret i32 %v
}
define void @set1067(i32 %v) {
  store i32 %v, ptr @g1067, align 4
  ret void
}
define i32 @get1067() {
  %v = load i32, ptr @g1067, align 4
  ret i32 %v
}
define void @set1068(i32 %v) {
  store i32 %v, ptr @g1068, align 4
  ret void
}
define i32 @get1068() {
  %v = load i32, ptr @g1068, align 4
  ret i32 %v
}
define void @set1069(i32 %v) {
  store i32 %v, ptr @g1069, align 4
  ret void
}
define i32 @get1069() {
  %v = load i32, ptr @g1069, align 4
  ret i32 %v
}
define void @set1070(i32 %v) {
  store i32 %v, ptr @g1070, align 4
  ret void
}
define i32 @get1070() {
  %v = load i32, ptr @g1070, align 4
  ret i32 %v
}
define void @set1071(i32 %v) {
  store i32 %v, ptr @g1071, align 4
  ret void
}
define i32 @get1071() {
  %v = load i32, ptr @g1071, align 4
  ret i32 %v
}
define void @set1072(i32 %v) {
  store i32 %v, ptr @g1072, align 4
  ret void
}
define i32 @get1072() {
  %v = load i32, ptr @g1072, align 4
  ret i32 %v
}
define void @set1073(i32 %v) {
  store i32 %v, ptr @g1073, align 4
  ret void
}
define i32 @get1073() {
  %v = load i32, ptr @g1073, align 4
  ret i32 %v
}
define void @set1074(i32 %v) {
  store i32 %v, ptr @g1074, align 4
  ret void
}
define i32 @get1074() {
  %v = load i32, ptr @g1074, align 4
  ret i32 %v
}
define void @set1075(i32 %v) {
  store i32 %v, ptr @g1075, align 4
  ret void
}
define i32 @get1075() {
  %v = load i32, ptr @g1075, align 4
  ret i32 %v
}
define void @set1076(i32 %v) {
  store i32 %v, ptr @g1076, align 4
  ret void
}
define i32 @get1076() {
  %v = load i32, ptr @g1076, align 4
  ret i32 %v
}
define void @set1077(i32 %v) {
  store i32 %v, ptr @g1077, align 4
  ret void
}
define i32 @get1077() {
  %v = load i32, ptr @g1077, align 4
  ret i32 %v
}
define void @set1078(i32 %v) {
  store i32 %v, ptr @g1078, align 4
  ret void
}
define i32 @get1078() {
  %v = load i32, ptr @g1078, align 4
  ret i32 %v
}
define void @set1079(i32 %v) {
  store i32 %v, ptr @g1079, align 4
  ret void
}
define i32 @get1079() {
  %v = load i32, ptr @g1079, align 4
  ret i32 %v
}
define void @set1080(i32 %v) {
  store i32 %v, ptr @g1080, align 4
  ret void
}
define i32 @get1080() {
  %v = load i32, ptr @g1080, align 4
  ret i32 %v
}
define void @set1081(i32 %v) {
  store i32 %v, ptr @g1081, align 4
  ret void
}
define i32 @get1081() {
  %v = load i32, ptr @g1081, align 4
  ret i32 %v
}
define void @set1082(i32 %v) {
  store i32 %v, ptr @g1082, align 4
  ret void
}
define i32 @get1082() {
  %v = load i32, ptr @g1082, align 4
  ret i32 %v
}
define void @set1083(i32 %v) {
  store i32 %v, ptr @g1083, align 4
  ret void
}
define i32 @get1083() {
  %v = load i32, ptr @g1083, align 4
  ret i32 %v
}
define void @set1084(i32 %v) {
  store i32 %v, ptr @g1084, align 4
  ret void
}
define i32 @get1084() {
  %v = load i32, ptr @g1084, align 4
  ret i32 %v
}
define void @set1085(i32 %v) {
  store i32 %v, ptr @g1085, align 4
  ret void
}
define i32 @get1085() {
  %v = load i32, ptr @g1085, align 4
  ret i32 %v
}
define void @set1086(i32 %v) {
  store i32 %v, ptr @g1086, align 4
  ret void
}
define i32 @get1086() {
  %v = load i32, ptr @g1086, align 4
  ret i32 %v
}
define void @set1087(i32 %v) {
  store i32 %v, ptr @g1087, align 4
  ret void
}
define i32 @get1087() {
  %v = load i32, ptr @g1087, align 4
  ret i32 %v
}
define void @set1088(i32 %v) {
  store i32 %v, ptr @g1088, align 4
  ret void
}
define i32 @get1088() {
  %v = load i32, ptr @g1088, align 4
  ret i32 %v
}
define void @set1089(i32 %v) {
  store i32 %v, ptr @g1089, align 4
  ret void
}
define i32 @get1089() {
  %v = load i32, ptr @g1089, align 4
  ret i32 %v
}
define void @set1090(i32 %v) {
  store i32 %v, ptr @g1090, align 4
  ret void
}
define i32 @get1090() {
  %v = load i32, ptr @g1090, align 4
  ret i32 %v
}
define void @set1091(i32 %v) {
  store i32 %v, ptr @g1091, align 4
  ret void
}
define i32 @get1091() {
  %v = load i32, ptr @g1091, align 4
  ret i32 %v
}
define void @set1092(i32 %v) {
  store i32 %v, ptr @g1092, align 4
  ret void
}
define i32 @get1092() {
  %v = load i32, ptr @g1092, align 4
  ret i32 %v
}
define void @set1093(i32 %v) {
  store i32 %v, ptr @g1093, align 4
  ret void
}
define i32 @get1093() {
  %v = load i32, ptr @g1093, align 4
  ret i32 %v
}
define void @set1094(i32 %v) {
  store i32 %v, ptr @g1094, align 4
  ret void
}
define i32 @get1094() {
  %v = load i32, ptr @g1094, align 4
  ret i32 %v
}
define void @set1095(i32 %v) {
  store i32 %v, ptr @g1095, align 4
  ret void
}
define i32 @get1095() {
  %v = load i32, ptr @g1095, align 4
  ret i32 %v
}
define void @set1096(i32 %v) {
  store i32 %v, ptr @g1096, align 4
  ret void
}
define i32 @get1096() {
  %v = load i32, ptr @g1096, align 4
  ret i32 %v
}
define void @set1097(i32 %v) {
  store i32 %v, ptr @g1097, align 4
  ret void
}
define i32 @get1097() {
  %v = load i32, ptr @g1097, align 4
  ret i32 %v
}
define void @set1098(i32 %v) {
  store i32 %v, ptr @g1098, align 4
  ret void
}
define i32 @get1098() {
  %v = load i32, ptr @g1098, align 4
  ret i32 %v
}
define void @set1099(i32 %v) {
  store i32 %v, ptr @g1099, align 4
  ret void
}
define i32 @get1099() {
  %v = load i32, ptr @g1099, align 4
  ret i32 %v
}
define void @set1100(i32 %v) {
  store i32 %v, ptr @g1100, align 4
  ret void
}
define i32 @get1100() {
  %v = load i32, ptr @g1100, align 4
  ret i32 %v
}
define void @set1101(i32 %v) {
  store i32 %v, ptr @g1101, align 4
  ret void
}
define i32 @get1101() {
  %v = load i32, ptr @g1101, align 4
  ret i32 %v
}
define void @set1102(i32 %v) {
  store i32 %v, ptr @g1102, align 4
  ret void
}
define i32 @get1102() {
  %v = load i32, ptr @g1102, align 4
  ret i32 %v
}
define void @set1103(i32 %v) {
  store i32 %v, ptr @g1103, align 4
  ret void
}
define i32 @get1103() {
  %v = load i32, ptr @g1103, align 4
  ret i32 %v
}
define void @set1104(i32 %v) {
  store i32 %v, ptr @g1104, align 4
  ret void
}
define i32 @get1104() {
  %v = load i32, ptr @g1104, align 4
  ret i32 %v
}
define void @set1105(i32 %v) {
  store i32 %v, ptr @g1105, align 4
  ret void
}
define i32 @get1105() {
  %v = load i32, ptr @g1105, align 4
  ret i32 %v
}
define void @set1106(i32 %v) {
  store i32 %v, ptr @g1106, align 4
  ret void
}
define i32 @get1106() {
  %v = load i32, ptr @g1106, align 4
  ret i32 %v
}
define void @set1107(i32 %v) {
  store i32 %v, ptr @g1107, align 4
  ret void
}
define i32 @get1107() {
  %v = load i32, ptr @g1107, align 4
  ret i32 %v
}
define void @set1108(i32 %v) {
  store i32 %v, ptr @g1108, align 4
  ret void
}
define i32 @get1108() {
  %v = load i32, ptr @g1108, align 4
  ret i32 %v
}
define void @set1109(i32 %v) {
  store i32 %v, ptr @g1109, align 4
  ret void
}
define i32 @get1109() {
  %v = load i32, ptr @g1109, align 4
  ret i32 %v
}
define void @set1110(i32 %v) {
  store i32 %v, ptr @g1110, align 4
  ret void
}
define i32 @get1110() {
  %v = load i32, ptr @g1110, align 4
  ret i32 %v
}
define void @set1111(i32 %v) {
  store i32 %v, ptr @g1111, align 4
  ret void
}
define i32 @get1111() {
  %v = load i32, ptr @g1111, align 4
  ret i32 %v
}
define void @set1112(i32 %v) {
  store i32 %v, ptr @g1112, align 4
  ret void
}
define i32 @get1112() {
  %v = load i32, ptr @g1112, align 4
  ret i32 %v
}
define void @set1113(i32 %v) {
  store i32 %v, ptr @g1113, align 4
  ret void
}
define i32 @get1113() {
  %v = load i32, ptr @g1113, align 4
  ret i32 %v
}
define void @set1114(i32 %v) {
  store i32 %v, ptr @g1114, align 4
  ret void
}
define i32 @get1114() {
  %v = load i32, ptr @g1114, align 4
  ret i32 %v
}
define void @set1115(i32 %v) {
  store i32 %v, ptr @g1115, align 4
  ret void
}
define i32 @get1115() {
  %v = load i32, ptr @g1115, align 4
  ret i32 %v
}
define void @set1116(i32 %v) {
  store i32 %v, ptr @g1116, align 4
  ret void
}
define i32 @get1116() {
  %v = load i32, ptr @g1116, align 4
  ret i32 %v
}
define void @set1117(i32 %v) {
  store i32 %v, ptr @g1117, align 4
  ret void
}
define i32 @get1117() {
  %v = load i32, ptr @g1117, align 4
  ret i32 %v
}
define void @set1118(i32 %v) {
  store i32 %v, ptr @g1118, align 4
  ret void
}
define i32 @get1118() {
  %v = load i32, ptr @g1118, align 4
  ret i32 %v
}
define void @set1119(i32 %v) {
  store i32 %v, ptr @g1119, align 4
  ret void
}
define i32 @get1119() {
  %v = load i32, ptr @g1119, align 4
  ret i32 %v
}
define void @set1120(i32 %v) {
  store i32 %v, ptr @g1120, align 4
  ret void
}
define i32 @get1120() {
  %v = load i32, ptr @g1120, align 4
  ret i32 %v
}
define void @set1121(i32 %v) {
  store i32 %v, ptr @g1121, align 4
  ret void
}
define i32 @get1121() {
  %v = load i32, ptr @g1121, align 4
  ret i32 %v
}
define void @set1122(i32 %v) {
  store i32 %v, ptr @g1122, align 4
  ret void
}
define i32 @get1122() {
  %v = load i32, ptr @g1122, align 4
  ret i32 %v
}
define void @set1123(i32 %v) {
  store i32 %v, ptr @g1123, align 4
  ret void
}
define i32 @get1123() {
  %v = load i32, ptr @g1123, align 4
  ret i32 %v
}
define void @set1124(i32 %v) {
  store i32 %v, ptr @g1124, align 4
  ret void
}
define i32 @get1124() {
  %v = load i32, ptr @g1124, align 4
  ret i32 %v
}
define void @set1125(i32 %v) {
  store i32 %v, ptr @g1125, align 4
  ret void
}
define i32 @get1125() {
  %v = load i32, ptr @g1125, align 4
  ret i32 %v
}
define void @set1126(i32 %v) {
  store i32 %v, ptr @g1126, align 4
  ret void
}
define i32 @get1126() {
  %v = load i32, ptr @g1126, align 4
  ret i32 %v
}
define void @set1127(i32 %v) {
  store i32 %v, ptr @g1127, align 4
  ret void
}
define i32 @get1127() {
  %v = load i32, ptr @g1127, align 4
  ret i32 %v
}
define void @set1128(i32 %v) {
  store i32 %v, ptr @g1128, align 4
  ret void
}
define i32 @get1128() {
  %v = load i32, ptr @g1128, align 4
  ret i32 %v
}
define void @set1129(i32 %v) {
  store i32 %v, ptr @g1129, align 4
  ret void
}
define i32 @get1129() {
  %v = load i32, ptr @g1129, align 4
  ret i32 %v
}
define void @set1130(i32 %v) {
  store i32 %v, ptr @g1130, align 4
  ret void
}
define i32 @get1130() {
  %v = load i32, ptr @g1130, align 4
  ret i32 %v
}
define void @set1131(i32 %v) {
  store i32 %v, ptr @g1131, align 4
  ret void
}
define i32 @get1131() {
  %v = load i32, ptr @g1131, align 4
  ret i32 %v
}
define void @set1132(i32 %v) {
  store i32 %v, ptr @g1132, align 4
  ret void
}
define i32 @get1132() {
  %v = load i32, ptr @g1132, align 4
  ret i32 %v
}
define void @set1133(i32 %v) {
  store i32 %v, ptr @g1133, align 4
  ret void
}
define i32 @get1133() {
  %v = load i32, ptr @g1133, align 4
  ret i32 %v
}
define void @set1134(i32 %v) {
  store i32 %v, ptr @g1134, align 4
  ret void
}
define i32 @get1134() {
  %v = load i32, ptr @g1134, align 4
  ret i32 %v
}
define void @set1135(i32 %v) {
  store i32 %v, ptr @g1135, align 4
  ret void
}
define i32 @get1135() {
  %v = load i32, ptr @g1135, align 4
  ret i32 %v
}
define void @set1136(i32 %v) {
  store i32 %v, ptr @g1136, align 4
  ret void
}
define i32 @get1136() {
  %v = load i32, ptr @g1136, align 4
  ret i32 %v
}
define void @set1137(i32 %v) {
  store i32 %v, ptr @g1137, align 4
  ret void
}
define i32 @get1137() {
  %v = load i32, ptr @g1137, align 4
  ret i32 %v
}
define void @set1138(i32 %v) {
  store i32 %v, ptr @g1138, align 4
  ret void
}
define i32 @get1138() {
  %v = load i32, ptr @g1138, align 4
  ret i32 %v
}
define void @set1139(i32 %v) {
  store i32 %v, ptr @g1139, align 4
  ret void
}
define i32 @get1139() {
  %v = load i32, ptr @g1139, align 4
  ret i32 %v
}
define void @set1140(i32 %v) {
  store i32 %v, ptr @g1140, align 4
  ret void
}
define i32 @get1140() {
  %v = load i32, ptr @g1140, align 4
  ret i32 %v
}
define void @set1141(i32 %v) {
  store i32 %v, ptr @g1141, align 4
  ret void
}
define i32 @get1141() {
  %v = load i32, ptr @g1141, align 4
  ret i32 %v
}
define void @set1142(i32 %v) {
  store i32 %v, ptr @g1142, align 4
  ret void
}
define i32 @get1142() {
  %v = load i32, ptr @g1142, align 4
  ret i32 %v
}
define void @set1143(i32 %v) {
  store i32 %v, ptr @g1143, align 4
  ret void
}
define i32 @get1143() {
  %v = load i32, ptr @g1143, align 4
  ret i32 %v
}
define void @set1144(i32 %v) {
  store i32 %v, ptr @g1144, align 4
  ret void
}
define i32 @get1144() {
  %v = load i32, ptr @g1144, align 4
  ret i32 %v
}
define void @set1145(i32 %v) {
  store i32 %v, ptr @g1145, align 4
  ret void
}
define i32 @get1145() {
  %v = load i32, ptr @g1145, align 4
  ret i32 %v
}
define void @set1146(i32 %v) {
  store i32 %v, ptr @g1146, align 4
  ret void
}
define i32 @get1146() {
  %v = load i32, ptr @g1146, align 4
  ret i32 %v
}
define void @set1147(i32 %v) {
  store i32 %v, ptr @g1147, align 4
  ret void
}
define i32 @get1147() {
  %v = load i32, ptr @g1147, align 4
  ret i32 %v
}
define void @set1148(i32 %v) {
  store i32 %v, ptr @g1148, align 4
  ret void
}
define i32 @get1148() {
  %v = load i32, ptr @g1148, align 4
  ret i32 %v
}
define void @set1149(i32 %v) {
  store i32 %v, ptr @g1149, align 4
  ret void
}
define i32 @get1149() {
  %v = load i32, ptr @g1149, align 4
  ret i32 %v
}
define void @set1150(i32 %v) {
  store i32 %v, ptr @g1150, align 4
  ret void
}
define i32 @get1150() {
  %v = load i32, ptr @g1150, align 4
  ret i32 %v
}
define void @set1151(i32 %v) {
  store i32 %v, ptr @g1151, align 4
  ret void
}
define i32 @get1151() {
  %v = load i32, ptr @g1151, align 4
  ret i32 %v
}
define void @set1152(i32 %v) {
  store i32 %v, ptr @g1152, align 4
  ret void
}
define i32 @get1152() {
  %v = load i32, ptr @g1152, align 4
  ret i32 %v
}
define void @set1153(i32 %v) {
  store i32 %v, ptr @g1153, align 4
  ret void
}
define i32 @get1153() {
  %v = load i32, ptr @g1153, align 4
  ret i32 %v
}
define void @set1154(i32 %v) {
  store i32 %v, ptr @g1154, align 4
  ret void
}
define i32 @get1154() {
  %v = load i32, ptr @g1154, align 4
  ret i32 %v
}
define void @set1155(i32 %v) {
  store i32 %v, ptr @g1155, align 4
  ret void
}
define i32 @get1155() {
  %v = load i32, ptr @g1155, align 4
  ret i32 %v
}
define void @set1156(i32 %v) {
  store i32 %v, ptr @g1156, align 4
  ret void
}
define i32 @get1156() {
  %v = load i32, ptr @g1156, align 4
  ret i32 %v
}
define void @set1157(i32 %v) {
  store i32 %v, ptr @g1157, align 4
  ret void
}
define i32 @get1157() {
  %v = load i32, ptr @g1157, align 4
  ret i32 %v
}
define void @set1158(i32 %v) {
  store i32 %v, ptr @g1158, align 4
  ret void
}
define i32 @get1158() {
  %v = load i32, ptr @g1158, align 4
  ret i32 %v
}
define void @set1159(i32 %v) {
  store i32 %v, ptr @g1159, align 4
  ret void
}
define i32 @get1159() {
  %v = load i32, ptr @g1159, align 4
  ret i32 %v
}
define void @set1160(i32 %v) {
  store i32 %v, ptr @g1160, align 4
  ret void
}
define i32 @get1160() {
  %v = load i32, ptr @g1160, align 4
  ret i32 %v
}
define void @set1161(i32 %v) {
  store i32 %v, ptr @g1161, align 4
  ret void
}
define i32 @get1161() {
  %v = load i32, ptr @g1161, align 4
  ret i32 %v
}
define void @set1162(i32 %v) {
  store i32 %v, ptr @g1162, align 4
  ret void
}
define i32 @get1162() {
  %v = load i32, ptr @g1162, align 4
  ret i32 %v
}
define void @set1163(i32 %v) {
  store i32 %v, ptr @g1163, align 4
  ret void
}
define i32 @get1163() {
  %v = load i32, ptr @g1163, align 4
  ret i32 %v
}
define void @set1164(i32 %v) {
  store i32 %v, ptr @g1164, align 4
  ret void
}
define i32 @get1164() {
  %v = load i32, ptr @g1164, align 4
  ret i32 %v
}
define void @set1165(i32 %v) {
  store i32 %v, ptr @g1165, align 4
  ret void
}
define i32 @get1165() {
  %v = load i32, ptr @g1165, align 4
  ret i32 %v
}
define void @set1166(i32 %v) {
  store i32 %v, ptr @g1166, align 4
  ret void
}
define i32 @get1166() {
  %v = load i32, ptr @g1166, align 4
  ret i32 %v
}
define void @set1167(i32 %v) {
  store i32 %v, ptr @g1167, align 4
  ret void
}
define i32 @get1167() {
  %v = load i32, ptr @g1167, align 4
  ret i32 %v
}
define void @set1168(i32 %v) {
  store i32 %v, ptr @g1168, align 4
  ret void
}
define i32 @get1168() {
  %v = load i32, ptr @g1168, align 4
  ret i32 %v
}
define void @set1169(i32 %v) {
  store i32 %v, ptr @g1169, align 4
  ret void
}
define i32 @get1169() {
  %v = load i32, ptr @g1169, align 4
  ret i32 %v
}
define void @set1170(i32 %v) {
  store i32 %v, ptr @g1170, align 4
  ret void
}
define i32 @get1170() {
  %v = load i32, ptr @g1170, align 4
  ret i32 %v
}
define void @set1171(i32 %v) {
  store i32 %v, ptr @g1171, align 4
  ret void
}
define i32 @get1171() {
  %v = load i32, ptr @g1171, align 4
  ret i32 %v
}
define void @set1172(i32 %v) {
  store i32 %v, ptr @g1172, align 4
  ret void
}
define i32 @get1172() {
  %v = load i32, ptr @g1172, align 4
  ret i32 %v
}
define void @set1173(i32 %v) {
  store i32 %v, ptr @g1173, align 4
  ret void
}
define i32 @get1173() {
  %v = load i32, ptr @g1173, align 4
  ret i32 %v
}
define void @set1174(i32 %v) {
  store i32 %v, ptr @g1174, align 4
  ret void
}
define i32 @get1174() {
  %v = load i32, ptr @g1174, align 4
  ret i32 %v
}
define void @set1175(i32 %v) {
  store i32 %v, ptr @g1175, align 4
  ret void
}
define i32 @get1175() {
  %v = load i32, ptr @g1175, align 4
  ret i32 %v
}
define void @set1176(i32 %v) {
  store i32 %v, ptr @g1176, align 4
  ret void
}
define i32 @get1176() {
  %v = load i32, ptr @g1176, align 4
  ret i32 %v
}
define void @set1177(i32 %v) {
  store i32 %v, ptr @g1177, align 4
  ret void
}
define i32 @get1177() {
  %v = load i32, ptr @g1177, align 4
  ret i32 %v
}
define void @set1178(i32 %v) {
  store i32 %v, ptr @g1178, align 4
  ret void
}
define i32 @get1178() {
  %v = load i32, ptr @g1178, align 4
  ret i32 %v
}
define void @set1179(i32 %v) {
  store i32 %v, ptr @g1179, align 4
  ret void
}
define i32 @get1179() {
  %v = load i32, ptr @g1179, align 4
  ret i32 %v
}
define void @set1180(i32 %v) {
  store i32 %v, ptr @g1180, align 4
  ret void
}
define i32 @get1180() {
  %v = load i32, ptr @g1180, align 4
  ret i32 %v
}
define void @set1181(i32 %v) {
  store i32 %v, ptr @g1181, align 4
  ret void
}
define i32 @get1181() {
  %v = load i32, ptr @g1181, align 4
  ret i32 %v
}
define void @set1182(i32 %v) {
  store i32 %v, ptr @g1182, align 4
  ret void
}
define i32 @get1182() {
  %v = load i32, ptr @g1182, align 4
  ret i32 %v
}
define void @set1183(i32 %v) {
  store i32 %v, ptr @g1183, align 4
  ret void
}
define i32 @get1183() {
  %v = load i32, ptr @g1183, align 4
  ret i32 %v
}
define void @set1184(i32 %v) {
  store i32 %v, ptr @g1184, align 4
  ret void
}
define i32 @get1184() {
  %v = load i32, ptr @g1184, align 4
  ret i32 %v
}
define void @set1185(i32 %v) {
  store i32 %v, ptr @g1185, align 4
  ret void
}
define i32 @get1185() {
  %v = load i32, ptr @g1185, align 4
  ret i32 %v
}
define void @set1186(i32 %v) {
  store i32 %v, ptr @g1186, align 4
  ret void
}
define i32 @get1186() {
  %v = load i32, ptr @g1186, align 4
  ret i32 %v
}
define void @set1187(i32 %v) {
  store i32 %v, ptr @g1187, align 4
  ret void
}
define i32 @get1187() {
  %v = load i32, ptr @g1187, align 4
  ret i32 %v
}
define void @set1188(i32 %v) {
  store i32 %v, ptr @g1188, align 4
  ret void
}
define i32 @get1188() {
  %v = load i32, ptr @g1188, align 4
  ret i32 %v
}
define void @set1189(i32 %v) {
  store i32 %v, ptr @g1189, align 4
  ret void
}
define i32 @get1189() {
  %v = load i32, ptr @g1189, align 4
  ret i32 %v
}
define void @set1190(i32 %v) {
  store i32 %v, ptr @g1190, align 4
  ret void
}
define i32 @get1190() {
  %v = load i32, ptr @g1190, align 4
  ret i32 %v
}
define void @set1191(i32 %v) {
  store i32 %v, ptr @g1191, align 4
  ret void
}
define i32 @get1191() {
  %v = load i32, ptr @g1191, align 4
  ret i32 %v
}
define void @set1192(i32 %v) {
  store i32 %v, ptr @g1192, align 4
  ret void
}
define i32 @get1192() {
  %v = load i32, ptr @g1192, align 4
  ret i32 %v
}
define void @set1193(i32 %v) {
  store i32 %v, ptr @g1193, align 4
  ret void
}
define i32 @get1193() {
  %v = load i32, ptr @g1193, align 4
  ret i32 %v
}
define void @set1194(i32 %v) {
  store i32 %v, ptr @g1194, align 4
  ret void
}
define i32 @get1194() {
  %v = load i32, ptr @g1194, align 4
  ret i32 %v
}
define void @set1195(i32 %v) {
  store i32 %v, ptr @g1195, align 4
  ret void
}
define i32 @get1195() {
  %v = load i32, ptr @g1195, align 4
  ret i32 %v
}
define void @set1196(i32 %v) {
  store i32 %v, ptr @g1196, align 4
  ret void
}
define i32 @get1196() {
  %v = load i32, ptr @g1196, align 4
  ret i32 %v
}
define void @set1197(i32 %v) {
  store i32 %v, ptr @g1197, align 4
  ret void
}
define i32 @get1197() {
  %v = load i32, ptr @g1197, align 4
  ret i32 %v
}
define void @set1198(i32 %v) {
  store i32 %v, ptr @g1198, align 4
  ret void
}
define i32 @get1198() {
  %v = load i32, ptr @g1198, align 4
  ret i32 %v
}
define void @set1199(i32 %v) {
  store i32 %v, ptr @g1199, align 4
  ret void
}
define i32 @get1199() {
  %v = load i32, ptr @g1199, align 4
  ret i32 %v
}
define void @set1200(i32 %v) {
  store i32 %v, ptr @g1200, align 4
  ret void
}
define i32 @get1200() {
  %v = load i32, ptr @g1200, align 4
  ret i32 %v
}
define void @set1201(i32 %v) {
  store i32 %v, ptr @g1201, align 4
  ret void
}
define i32 @get1201() {
  %v = load i32, ptr @g1201, align 4
  ret i32 %v
}
define void @set1202(i32 %v) {
  store i32 %v, ptr @g1202, align 4
  ret void
}
define i32 @get1202() {
  %v = load i32, ptr @g1202, align 4
  ret i32 %v
}
define void @set1203(i32 %v) {
  store i32 %v, ptr @g1203, align 4
  ret void
}
define i32 @get1203() {
  %v = load i32, ptr @g1203, align 4
  ret i32 %v
}
define void @set1204(i32 %v) {
  store i32 %v, ptr @g1204, align 4
  ret void
}
define i32 @get1204() {
  %v = load i32, ptr @g1204, align 4
  ret i32 %v
}
define void @set1205(i32 %v) {
  store i32 %v, ptr @g1205, align 4
  ret void
}
define i32 @get1205() {
  %v = load i32, ptr @g1205, align 4
  ret i32 %v
}
define void @set1206(i32 %v) {
  store i32 %v, ptr @g1206, align 4
  ret void
}
define i32 @get1206() {
  %v = load i32, ptr @g1206, align 4
  ret i32 %v
}
define void @set1207(i32 %v) {
  store i32 %v, ptr @g1207, align 4
  ret void
}
define i32 @get1207() {
  %v = load i32, ptr @g1207, align 4
  ret i32 %v
}
define void @set1208(i32 %v) {
  store i32 %v, ptr @g1208, align 4
  ret void
}
define i32 @get1208() {
  %v = load i32, ptr @g1208, align 4
  ret i32 %v
}
define void @set1209(i32 %v) {
  store i32 %v, ptr @g1209, align 4
  ret void
}
define i32 @get1209() {
  %v = load i32, ptr @g1209, align 4
  ret i32 %v
}
define void @set1210(i32 %v) {
  store i32 %v, ptr @g1210, align 4
  ret void
}
define i32 @get1210() {
  %v = load i32, ptr @g1210, align 4
  ret i32 %v
}
define void @set1211(i32 %v) {
  store i32 %v, ptr @g1211, align 4
  ret void
}
define i32 @get1211() {
  %v = load i32, ptr @g1211, align 4
  ret i32 %v
}
define void @set1212(i32 %v) {
  store i32 %v, ptr @g1212, align 4
  ret void
}
define i32 @get1212() {
  %v = load i32, ptr @g1212, align 4
  ret i32 %v
}
define void @set1213(i32 %v) {
  store i32 %v, ptr @g1213, align 4
  ret void
}
define i32 @get1213() {
  %v = load i32, ptr @g1213, align 4
  ret i32 %v
}
define void @set1214(i32 %v) {
  store i32 %v, ptr @g1214, align 4
  ret void
}
define i32 @get1214() {
  %v = load i32, ptr @g1214, align 4
  ret i32 %v
}
define void @set1215(i32 %v) {
  store i32 %v, ptr @g1215, align 4
  ret void
}
define i32 @get1215() {
  %v = load i32, ptr @g1215, align 4
  ret i32 %v
}
define void @set1216(i32 %v) {
  store i32 %v, ptr @g1216, align 4
  ret void
}
define i32 @get1216() {
  %v = load i32, ptr @g1216, align 4
  ret i32 %v
}
define void @set1217(i32 %v) {
  store i32 %v, ptr @g1217, align 4
  ret void
}
define i32 @get1217() {
  %v = load i32, ptr @g1217, align 4
  ret i32 %v
}
define void @set1218(i32 %v) {
  store i32 %v, ptr @g1218, align 4
  ret void
}
define i32 @get1218() {
  %v = load i32, ptr @g1218, align 4
  ret i32 %v
}
define void @set1219(i32 %v) {
  store i32 %v, ptr @g1219, align 4
  ret void
}
define i32 @get1219() {
  %v = load i32, ptr @g1219, align 4
  ret i32 %v
}
define void @set1220(i32 %v) {
  store i32 %v, ptr @g1220, align 4
  ret void
}
define i32 @get1220() {
  %v = load i32, ptr @g1220, align 4
  ret i32 %v
}
define void @set1221(i32 %v) {
  store i32 %v, ptr @g1221, align 4
  ret void
}
define i32 @get1221() {
  %v = load i32, ptr @g1221, align 4
  ret i32 %v
}
define void @set1222(i32 %v) {
  store i32 %v, ptr @g1222, align 4
  ret void
}
define i32 @get1222() {
  %v = load i32, ptr @g1222, align 4
  ret i32 %v
}
define void @set1223(i32 %v) {
  store i32 %v, ptr @g1223, align 4
  ret void
}
define i32 @get1223() {
  %v = load i32, ptr @g1223, align 4
  ret i32 %v
}
define void @set1224(i32 %v) {
  store i32 %v, ptr @g1224, align 4
  ret void
}
define i32 @get1224() {
  %v = load i32, ptr @g1224, align 4
  ret i32 %v
}
define void @set1225(i32 %v) {
  store i32 %v, ptr @g1225, align 4
  ret void
}
define i32 @get1225() {
  %v = load i32, ptr @g1225, align 4
  ret i32 %v
}
define void @set1226(i32 %v) {
  store i32 %v, ptr @g1226, align 4
  ret void
}
define i32 @get1226() {
  %v = load i32, ptr @g1226, align 4
  ret i32 %v
}
define void @set1227(i32 %v) {
  store i32 %v, ptr @g1227, align 4
  ret void
}
define i32 @get1227() {
  %v = load i32, ptr @g1227, align 4
  ret i32 %v
}
define void @set1228(i32 %v) {
  store i32 %v, ptr @g1228, align 4
  ret void
}
define i32 @get1228() {
  %v = load i32, ptr @g1228, align 4
  ret i32 %v
}
define void @set1229(i32 %v) {
  store i32 %v, ptr @g1229, align 4
  ret void
}
define i32 @get1229() {
  %v = load i32, ptr @g1229, align 4
  ret i32 %v
}
define void @set1230(i32 %v) {
  store i32 %v, ptr @g1230, align 4
  ret void
}
define i32 @get1230() {
  %v = load i32, ptr @g1230, align 4
  ret i32 %v
}
define void @set1231(i32 %v) {
  store i32 %v, ptr @g1231, align 4
  ret void
}
define i32 @get1231() {
  %v = load i32, ptr @g1231, align 4
  ret i32 %v
}
define void @set1232(i32 %v) {
  store i32 %v, ptr @g1232, align 4
  ret void
}
define i32 @get1232() {
  %v = load i32, ptr @g1232, align 4
  ret i32 %v
}
define void @set1233(i32 %v) {
  store i32 %v, ptr @g1233, align 4
  ret void
}
define i32 @get1233() {
  %v = load i32, ptr @g1233, align 4
  ret i32 %v
}
define void @set1234(i32 %v) {
  store i32 %v, ptr @g1234, align 4
  ret void
}
define i32 @get1234() {
  %v = load i32, ptr @g1234, align 4
  ret i32 %v
}
define void @set1235(i32 %v) {
  store i32 %v, ptr @g1235, align 4
  ret void
}
define i32 @get1235() {
  %v = load i32, ptr @g1235, align 4
  ret i32 %v
}
define void @set1236(i32 %v) {
  store i32 %v, ptr @g1236, align 4
  ret void
}
define i32 @get1236() {
  %v = load i32, ptr @g1236, align 4
  ret i32 %v
}
define void @set1237(i32 %v) {
  store i32 %v, ptr @g1237, align 4
  ret void
}
define i32 @get1237() {
  %v = load i32, ptr @g1237, align 4
  ret i32 %v
}
define void @set1238(i32 %v) {
  store i32 %v, ptr @g1238, align 4
  ret void
}
define i32 @get1238() {
  %v = load i32, ptr @g1238, align 4
  ret i32 %v
}
define void @set1239(i32 %v) {
  store i32 %v, ptr @g1239, align 4
  ret void
}
define i32 @get1239() {
  %v = load i32, ptr @g1239, align 4
  ret i32 %v
}
define void @set1240(i32 %v) {
  store i32 %v, ptr @g1240, align 4
  ret void
}
define i32 @get1240() {
  %v = load i32, ptr @g1240, align 4
  ret i32 %v
}
define void @set1241(i32 %v) {
  store i32 %v, ptr @g1241, align 4
  ret void
}
define i32 @get1241() {
  %v = load i32, ptr @g1241, align 4
  ret i32 %v
}
define void @set1242(i32 %v) {
  store i32 %v, ptr @g1242, align 4
  ret void
}
define i32 @get1242() {
  %v = load i32, ptr @g1242, align 4
  ret i32 %v
}
define void @set1243(i32 %v) {
  store i32 %v, ptr @g1243, align 4
  ret void
}
define i32 @get1243() {
  %v = load i32, ptr @g1243, align 4
  ret i32 %v
}
define void @set1244(i32 %v) {
  store i32 %v, ptr @g1244, align 4
  ret void
}
define i32 @get1244() {
  %v = load i32, ptr @g1244, align 4
  ret i32 %v
}
define void @set1245(i32 %v) {
  store i32 %v, ptr @g1245, align 4
  ret void
}
define i32 @get1245() {
  %v = load i32, ptr @g1245, align 4
  ret i32 %v
}
define void @set1246(i32 %v) {
  store i32 %v, ptr @g1246, align 4
  ret void
}
define i32 @get1246() {
  %v = load i32, ptr @g1246, align 4
  ret i32 %v
}
define void @set1247(i32 %v) {
  store i32 %v, ptr @g1247, align 4
  ret void
}
define i32 @get1247() {
  %v = load i32, ptr @g1247, align 4
  ret i32 %v
}
define void @set1248(i32 %v) {
  store i32 %v, ptr @g1248, align 4
  ret void
}
define i32 @get1248() {
  %v = load i32, ptr @g1248, align 4
  ret i32 %v
}
define void @set1249(i32 %v) {
  store i32 %v, ptr @g1249, align 4
  ret void
}
define i32 @get1249() {
  %v = load i32, ptr @g1249, align 4
  ret i32 %v
}
define void @set1250(i32 %v) {
  store i32 %v, ptr @g1250, align 4
  ret void
}
define i32 @get1250() {
  %v = load i32, ptr @g1250, align 4
  ret i32 %v
}
define void @set1251(i32 %v) {
  store i32 %v, ptr @g1251, align 4
  ret void
}
define i32 @get1251() {
  %v = load i32, ptr @g1251, align 4
  ret i32 %v
}
define void @set1252(i32 %v) {
  store i32 %v, ptr @g1252, align 4
  ret void
}
define i32 @get1252() {
  %v = load i32, ptr @g1252, align 4
  ret i32 %v
}
define void @set1253(i32 %v) {
  store i32 %v, ptr @g1253, align 4
  ret void
}
define i32 @get1253() {
  %v = load i32, ptr @g1253, align 4
  ret i32 %v
}
define void @set1254(i32 %v) {
  store i32 %v, ptr @g1254, align 4
  ret void
}
define i32 @get1254() {
  %v = load i32, ptr @g1254, align 4
  ret i32 %v
}
define void @set1255(i32 %v) {
  store i32 %v, ptr @g1255, align 4
  ret void
}
define i32 @get1255() {
  %v = load i32, ptr @g1255, align 4
  ret i32 %v
}
define void @set1256(i32 %v) {
  store i32 %v, ptr @g1256, align 4
  ret void
}
define i32 @get1256() {
  %v = load i32, ptr @g1256, align 4
  ret i32 %v
}
define void @set1257(i32 %v) {
  store i32 %v, ptr @g1257, align 4
  ret void
}
define i32 @get1257() {
  %v = load i32, ptr @g1257, align 4
  ret i32 %v
}
define void @set1258(i32 %v) {
  store i32 %v, ptr @g1258, align 4
  ret void
}
define i32 @get1258() {
  %v = load i32, ptr @g1258, align 4
  ret i32 %v
}
define void @set1259(i32 %v) {
  store i32 %v, ptr @g1259, align 4
  ret void
}
define i32 @get1259() {
  %v = load i32, ptr @g1259, align 4
  ret i32 %v
}
define void @set1260(i32 %v) {
  store i32 %v, ptr @g1260, align 4
  ret void
}
define i32 @get1260() {
  %v = load i32, ptr @g1260, align 4
  ret i32 %v
}
define void @set1261(i32 %v) {
  store i32 %v, ptr @g1261, align 4
  ret void
}
define i32 @get1261() {
  %v = load i32, ptr @g1261, align 4
  ret i32 %v
}
define void @set1262(i32 %v) {
  store i32 %v, ptr @g1262, align 4
  ret void
}
define i32 @get1262() {
  %v = load i32, ptr @g1262, align 4
  ret i32 %v
}
define void @set1263(i32 %v) {
  store i32 %v, ptr @g1263, align 4
  ret void
}
define i32 @get1263() {
  %v = load i32, ptr @g1263, align 4
  ret i32 %v
}
define void @set1264(i32 %v) {
  store i32 %v, ptr @g1264, align 4
  ret void
}
define i32 @get1264() {
  %v = load i32, ptr @g1264, align 4
  ret i32 %v
}
define void @set1265(i32 %v) {
  store i32 %v, ptr @g1265, align 4
  ret void
}
define i32 @get1265() {
  %v = load i32, ptr @g1265, align 4
  ret i32 %v
}
define void @set1266(i32 %v) {
  store i32 %v, ptr @g1266, align 4
  ret void
}
define i32 @get1266() {
  %v = load i32, ptr @g1266, align 4
  ret i32 %v
}
define void @set1267(i32 %v) {
  store i32 %v, ptr @g1267, align 4
  ret void
}
define i32 @get1267() {
  %v = load i32, ptr @g1267, align 4
  ret i32 %v
}
define void @set1268(i32 %v) {
  store i32 %v, ptr @g1268, align 4
  ret void
}
define i32 @get1268() {
  %v = load i32, ptr @g1268, align 4
  ret i32 %v
}
define void @set1269(i32 %v) {
  store i32 %v, ptr @g1269, align 4
  ret void
}
define i32 @get1269() {
  %v = load i32, ptr @g1269, align 4
  ret i32 %v
}
define void @set1270(i32 %v) {
  store i32 %v, ptr @g1270, align 4
  ret void
}
define i32 @get1270() {
  %v = load i32, ptr @g1270, align 4
  ret i32 %v
}
define void @set1271(i32 %v) {
  store i32 %v, ptr @g1271, align 4
  ret void
}
define i32 @get1271() {
  %v = load i32, ptr @g1271, align 4
  ret i32 %v
}
define void @set1272(i32 %v) {
  store i32 %v, ptr @g1272, align 4
  ret void
}
define i32 @get1272() {
  %v = load i32, ptr @g1272, align 4
  ret i32 %v
}
define void @set1273(i32 %v) {
  store i32 %v, ptr @g1273, align 4
  ret void
}
define i32 @get1273() {
  %v = load i32, ptr @g1273, align 4
  ret i32 %v
}
define void @set1274(i32 %v) {
  store i32 %v, ptr @g1274, align 4
  ret void
}
define i32 @get1274() {
  %v = load i32, ptr @g1274, align 4
  ret i32 %v
}
define void @set1275(i32 %v) {
  store i32 %v, ptr @g1275, align 4
  ret void
}
define i32 @get1275() {
  %v = load i32, ptr @g1275, align 4
  ret i32 %v
}
define void @set1276(i32 %v) {
  store i32 %v, ptr @g1276, align 4
  ret void
}
define i32 @get1276() {
  %v = load i32, ptr @g1276, align 4
  ret i32 %v
}
define void @set1277(i32 %v) {
  store i32 %v, ptr @g1277, align 4
  ret void
}
define i32 @get1277() {
  %v = load i32, ptr @g1277, align 4
  ret i32 %v
}
define void @set1278(i32 %v) {
  store i32 %v, ptr @g1278, align 4
  ret void
}
define i32 @get1278() {
  %v = load i32, ptr @g1278, align 4
  ret i32 %v
}
define void @set1279(i32 %v) {
  store i32 %v, ptr @g1279, align 4
  ret void
}
define i32 @get1279() {
  %v = load i32, ptr @g1279, align 4
  ret i32 %v
}
define void @set1280(i32 %v) {
  store i32 %v, ptr @g1280, align 4
  ret void
}
define i32 @get1280() {
  %v = load i32, ptr @g1280, align 4
  ret i32 %v
}
define void @set1281(i32 %v) {
  store i32 %v, ptr @g1281, align 4
  ret void
}
define i32 @get1281() {
  %v = load i32, ptr @g1281, align 4
  ret i32 %v
}
define void @set1282(i32 %v) {
  store i32 %v, ptr @g1282, align 4
  ret void
}
define i32 @get1282() {
  %v = load i32, ptr @g1282, align 4
  ret i32 %v
}
define void @set1283(i32 %v) {
  store i32 %v, ptr @g1283, align 4
  ret void
}
define i32 @get1283() {
  %v = load i32, ptr @g1283, align 4
  ret i32 %v
}
define void @set1284(i32 %v) {
  store i32 %v, ptr @g1284, align 4
  ret void
}
define i32 @get1284() {
  %v = load i32, ptr @g1284, align 4
  ret i32 %v
}
define void @set1285(i32 %v) {
  store i32 %v, ptr @g1285, align 4
  ret void
}
define i32 @get1285() {
  %v = load i32, ptr @g1285, align 4
  ret i32 %v
}
define void @set1286(i32 %v) {
  store i32 %v, ptr @g1286, align 4
  ret void
}
define i32 @get1286() {
  %v = load i32, ptr @g1286, align 4
  ret i32 %v
}
define void @set1287(i32 %v) {
  store i32 %v, ptr @g1287, align 4
  ret void
}
define i32 @get1287() {
  %v = load i32, ptr @g1287, align 4
  ret i32 %v
}
define void @set1288(i32 %v) {
  store i32 %v, ptr @g1288, align 4
  ret void
}
define i32 @get1288() {
  %v = load i32, ptr @g1288, align 4
  ret i32 %v
}
define void @set1289(i32 %v) {
  store i32 %v, ptr @g1289, align 4
  ret void
}
define i32 @get1289() {
  %v = load i32, ptr @g1289, align 4
  ret i32 %v
}
define void @set1290(i32 %v) {
  store i32 %v, ptr @g1290, align 4
  ret void
}
define i32 @get1290() {
  %v = load i32, ptr @g1290, align 4
  ret i32 %v
}
define void @set1291(i32 %v) {
  store i32 %v, ptr @g1291, align 4
  ret void
}
define i32 @get1291() {
  %v = load i32, ptr @g1291, align 4
  ret i32 %v
}
define void @set1292(i32 %v) {
  store i32 %v, ptr @g1292, align 4
  ret void
}
define i32 @get1292() {
  %v = load i32, ptr @g1292, align 4
  ret i32 %v
}
define void @set1293(i32 %v) {
  store i32 %v, ptr @g1293, align 4
  ret void
}
define i32 @get1293() {
  %v = load i32, ptr @g1293, align 4
  ret i32 %v
}
define void @set1294(i32 %v) {
  store i32 %v, ptr @g1294, align 4
  ret void
}
define i32 @get1294() {
  %v = load i32, ptr @g1294, align 4
  ret i32 %v
}
define void @set1295(i32 %v) {
  store i32 %v, ptr @g1295, align 4
  ret void
}
define i32 @get1295() {
  %v = load i32, ptr @g1295, align 4
  ret i32 %v
}
define void @set1296(i32 %v) {
  store i32 %v, ptr @g1296, align 4
  ret void
}
define i32 @get1296() {
  %v = load i32, ptr @g1296, align 4
  ret i32 %v
}
define void @set1297(i32 %v) {
  store i32 %v, ptr @g1297, align 4
  ret void
}
define i32 @get1297() {
  %v = load i32, ptr @g1297, align 4
  ret i32 %v
}
define void @set1298(i32 %v) {
  store i32 %v, ptr @g1298, align 4
  ret void
}
define i32 @get1298() {
  %v = load i32, ptr @g1298, align 4
  ret i32 %v
}
define void @set1299(i32 %v) {
  store i32 %v, ptr @g1299, align 4
  ret void
}
define i32 @get1299() {
  %v = load i32, ptr @g1299, align 4
  ret i32 %v
}
define void @set1300(i32 %v) {
  store i32 %v, ptr @g1300, align 4
  ret void
}
define i32 @get1300() {
  %v = load i32, ptr @g1300, align 4
  ret i32 %v
}
define void @set1301(i32 %v) {
  store i32 %v, ptr @g1301, align 4
  ret void
}
define i32 @get1301() {
  %v = load i32, ptr @g1301, align 4
  ret i32 %v
}
define void @set1302(i32 %v) {
  store i32 %v, ptr @g1302, align 4
  ret void
}
define i32 @get1302() {
  %v = load i32, ptr @g1302, align 4
  ret i32 %v
}
define void @set1303(i32 %v) {
  store i32 %v, ptr @g1303, align 4
  ret void
}
define i32 @get1303() {
  %v = load i32, ptr @g1303, align 4
  ret i32 %v
}
define void @set1304(i32 %v) {
  store i32 %v, ptr @g1304, align 4
  ret void
}
define i32 @get1304() {
  %v = load i32, ptr @g1304, align 4
  ret i32 %v
}
define void @set1305(i32 %v) {
  store i32 %v, ptr @g1305, align 4
  ret void
}
define i32 @get1305() {
  %v = load i32, ptr @g1305, align 4
  ret i32 %v
}
define void @set1306(i32 %v) {
  store i32 %v, ptr @g1306, align 4
  ret void
}
define i32 @get1306() {
  %v = load i32, ptr @g1306, align 4
  ret i32 %v
}
define void @set1307(i32 %v) {
  store i32 %v, ptr @g1307, align 4
  ret void
}
define i32 @get1307() {
  %v = load i32, ptr @g1307, align 4
  ret i32 %v
}
define void @set1308(i32 %v) {
  store i32 %v, ptr @g1308, align 4
  ret void
}
define i32 @get1308() {
  %v = load i32, ptr @g1308, align 4
  ret i32 %v
}
define void @set1309(i32 %v) {
  store i32 %v, ptr @g1309, align 4
  ret void
}
define i32 @get1309() {
  %v = load i32, ptr @g1309, align 4
  ret i32 %v
}
define void @set1310(i32 %v) {
  store i32 %v, ptr @g1310, align 4
  ret void
}
define i32 @get1310() {
  %v = load i32, ptr @g1310, align 4
  ret i32 %v
}
define void @set1311(i32 %v) {
  store i32 %v, ptr @g1311, align 4
  ret void
}
define i32 @get1311() {
  %v = load i32, ptr @g1311, align 4
  ret i32 %v
}
define void @set1312(i32 %v) {
  store i32 %v, ptr @g1312, align 4
  ret void
}
define i32 @get1312() {
  %v = load i32, ptr @g1312, align 4
  ret i32 %v
}
define void @set1313(i32 %v) {
  store i32 %v, ptr @g1313, align 4
  ret void
}
define i32 @get1313() {
  %v = load i32, ptr @g1313, align 4
  ret i32 %v
}
define void @set1314(i32 %v) {
  store i32 %v, ptr @g1314, align 4
  ret void
}
define i32 @get1314() {
  %v = load i32, ptr @g1314, align 4
  ret i32 %v
}
define void @set1315(i32 %v) {
  store i32 %v, ptr @g1315, align 4
  ret void
}
define i32 @get1315() {
  %v = load i32, ptr @g1315, align 4
  ret i32 %v
}
define void @set1316(i32 %v) {
  store i32 %v, ptr @g1316, align 4
  ret void
}
define i32 @get1316() {
  %v = load i32, ptr @g1316, align 4
  ret i32 %v
}
define void @set1317(i32 %v) {
  store i32 %v, ptr @g1317, align 4
  ret void
}
define i32 @get1317() {
  %v = load i32, ptr @g1317, align 4
  ret i32 %v
}
define void @set1318(i32 %v) {
  store i32 %v, ptr @g1318, align 4
  ret void
}
define i32 @get1318() {
  %v = load i32, ptr @g1318, align 4
  ret i32 %v
}
define void @set1319(i32 %v) {
  store i32 %v, ptr @g1319, align 4
  ret void
}
define i32 @get1319() {
  %v = load i32, ptr @g1319, align 4
  ret i32 %v
}
define void @set1320(i32 %v) {
  store i32 %v, ptr @g1320, align 4
  ret void
}
define i32 @get1320() {
  %v = load i32, ptr @g1320, align 4
  ret i32 %v
}
define void @set1321(i32 %v) {
  store i32 %v, ptr @g1321, align 4
  ret void
}
define i32 @get1321() {
  %v = load i32, ptr @g1321, align 4
  ret i32 %v
}
define void @set1322(i32 %v) {
  store i32 %v, ptr @g1322, align 4
  ret void
}
define i32 @get1322() {
  %v = load i32, ptr @g1322, align 4
  ret i32 %v
}
define void @set1323(i32 %v) {
  store i32 %v, ptr @g1323, align 4
  ret void
}
define i32 @get1323() {
  %v = load i32, ptr @g1323, align 4
  ret i32 %v
}
define void @set1324(i32 %v) {
  store i32 %v, ptr @g1324, align 4
  ret void
}
define i32 @get1324() {
  %v = load i32, ptr @g1324, align 4
  ret i32 %v
}
define void @set1325(i32 %v) {
  store i32 %v, ptr @g1325, align 4
  ret void
}
define i32 @get1325() {
  %v = load i32, ptr @g1325, align 4
  ret i32 %v
}
define void @set1326(i32 %v) {
  store i32 %v, ptr @g1326, align 4
  ret void
}
define i32 @get1326() {
  %v = load i32, ptr @g1326, align 4
  ret i32 %v
}
define void @set1327(i32 %v) {
  store i32 %v, ptr @g1327, align 4
  ret void
}
define i32 @get1327() {
  %v = load i32, ptr @g1327, align 4
  ret i32 %v
}
define void @set1328(i32 %v) {
  store i32 %v, ptr @g1328, align 4
  ret void
}
define i32 @get1328() {
  %v = load i32, ptr @g1328, align 4
  ret i32 %v
}
define void @set1329(i32 %v) {
  store i32 %v, ptr @g1329, align 4
  ret void
}
define i32 @get1329() {
  %v = load i32, ptr @g1329, align 4
  ret i32 %v
}
define void @set1330(i32 %v) {
  store i32 %v, ptr @g1330, align 4
  ret void
}
define i32 @get1330() {
  %v = load i32, ptr @g1330, align 4
  ret i32 %v
}
define void @set1331(i32 %v) {
  store i32 %v, ptr @g1331, align 4
  ret void
}
define i32 @get1331() {
  %v = load i32, ptr @g1331, align 4
  ret i32 %v
}
define void @set1332(i32 %v) {
  store i32 %v, ptr @g1332, align 4
  ret void
}
define i32 @get1332() {
  %v = load i32, ptr @g1332, align 4
  ret i32 %v
}
define void @set1333(i32 %v) {
  store i32 %v, ptr @g1333, align 4
  ret void
}
define i32 @get1333() {
  %v = load i32, ptr @g1333, align 4
  ret i32 %v
}
define void @set1334(i32 %v) {
  store i32 %v, ptr @g1334, align 4
  ret void
}
define i32 @get1334() {
  %v = load i32, ptr @g1334, align 4
  ret i32 %v
}
define void @set1335(i32 %v) {
  store i32 %v, ptr @g1335, align 4
  ret void
}
define i32 @get1335() {
  %v = load i32, ptr @g1335, align 4
  ret i32 %v
}
define void @set1336(i32 %v) {
  store i32 %v, ptr @g1336, align 4
  ret void
}
define i32 @get1336() {
  %v = load i32, ptr @g1336, align 4
  ret i32 %v
}
define void @set1337(i32 %v) {
  store i32 %v, ptr @g1337, align 4
  ret void
}
define i32 @get1337() {
  %v = load i32, ptr @g1337, align 4
  ret i32 %v
}
define void @set1338(i32 %v) {
  store i32 %v, ptr @g1338, align 4
  ret void
}
define i32 @get1338() {
  %v = load i32, ptr @g1338, align 4
  ret i32 %v
}
define void @set1339(i32 %v) {
  store i32 %v, ptr @g1339, align 4
  ret void
}
define i32 @get1339() {
  %v = load i32, ptr @g1339, align 4
  ret i32 %v
}
define void @set1340(i32 %v) {
  store i32 %v, ptr @g1340, align 4
  ret void
}
define i32 @get1340() {
  %v = load i32, ptr @g1340, align 4
  ret i32 %v
}
define void @set1341(i32 %v) {
  store i32 %v, ptr @g1341, align 4
  ret void
}
define i32 @get1341() {
  %v = load i32, ptr @g1341, align 4
  ret i32 %v
}
define void @set1342(i32 %v) {
  store i32 %v, ptr @g1342, align 4
  ret void
}
define i32 @get1342() {
  %v = load i32, ptr @g1342, align 4
  ret i32 %v
}
define void @set1343(i32 %v) {
  store i32 %v, ptr @g1343, align 4
  ret void
}
define i32 @get1343() {
  %v = load i32, ptr @g1343, align 4
  ret i32 %v
}
define void @set1344(i32 %v) {
  store i32 %v, ptr @g1344, align 4
  ret void
}
define i32 @get1344() {
  %v = load i32, ptr @g1344, align 4
  ret i32 %v
}
define void @set1345(i32 %v) {
  store i32 %v, ptr @g1345, align 4
  ret void
}
define i32 @get1345() {
  %v = load i32, ptr @g1345, align 4
  ret i32 %v
}
define void @set1346(i32 %v) {
  store i32 %v, ptr @g1346, align 4
  ret void
}
define i32 @get1346() {
  %v = load i32, ptr @g1346, align 4
  ret i32 %v
}
define void @set1347(i32 %v) {
  store i32 %v, ptr @g1347, align 4
  ret void
}
define i32 @get1347() {
  %v = load i32, ptr @g1347, align 4
  ret i32 %v
}
define void @set1348(i32 %v) {
  store i32 %v, ptr @g1348, align 4
  ret void
}
define i32 @get1348() {
  %v = load i32, ptr @g1348, align 4
  ret i32 %v
}
define void @set1349(i32 %v) {
  store i32 %v, ptr @g1349, align 4
  ret void
}
define i32 @get1349() {
  %v = load i32, ptr @g1349, align 4
  ret i32 %v
}
define void @set1350(i32 %v) {
  store i32 %v, ptr @g1350, align 4
  ret void
}
define i32 @get1350() {
  %v = load i32, ptr @g1350, align 4
  ret i32 %v
}
define void @set1351(i32 %v) {
  store i32 %v, ptr @g1351, align 4
  ret void
}
define i32 @get1351() {
  %v = load i32, ptr @g1351, align 4
  ret i32 %v
}
define void @set1352(i32 %v) {
  store i32 %v, ptr @g1352, align 4
  ret void
}
define i32 @get1352() {
  %v = load i32, ptr @g1352, align 4
  ret i32 %v
}
define void @set1353(i32 %v) {
  store i32 %v, ptr @g1353, align 4
  ret void
}
define i32 @get1353() {
  %v = load i32, ptr @g1353, align 4
  ret i32 %v
}
define void @set1354(i32 %v) {
  store i32 %v, ptr @g1354, align 4
  ret void
}
define i32 @get1354() {
  %v = load i32, ptr @g1354, align 4
  ret i32 %v
}
define void @set1355(i32 %v) {
  store i32 %v, ptr @g1355, align 4
  ret void
}
define i32 @get1355() {
  %v = load i32, ptr @g1355, align 4
  ret i32 %v
}
define void @set1356(i32 %v) {
  store i32 %v, ptr @g1356, align 4
  ret void
}
define i32 @get1356() {
  %v = load i32, ptr @g1356, align 4
  ret i32 %v
}
define void @set1357(i32 %v) {
  store i32 %v, ptr @g1357, align 4
  ret void
}
define i32 @get1357() {
  %v = load i32, ptr @g1357, align 4
  ret i32 %v
}
define void @set1358(i32 %v) {
  store i32 %v, ptr @g1358, align 4
  ret void
}
define i32 @get1358() {
  %v = load i32, ptr @g1358, align 4
  ret i32 %v
}
define void @set1359(i32 %v) {
  store i32 %v, ptr @g1359, align 4
  ret void
}
define i32 @get1359() {
  %v = load i32, ptr @g1359, align 4
  ret i32 %v
}
define void @set1360(i32 %v) {
  store i32 %v, ptr @g1360, align 4
  ret void
}
define i32 @get1360() {
  %v = load i32, ptr @g1360, align 4
  ret i32 %v
}
define void @set1361(i32 %v) {
  store i32 %v, ptr @g1361, align 4
  ret void
}
define i32 @get1361() {
  %v = load i32, ptr @g1361, align 4
  ret i32 %v
}
define void @set1362(i32 %v) {
  store i32 %v, ptr @g1362, align 4
  ret void
}
define i32 @get1362() {
  %v = load i32, ptr @g1362, align 4
  ret i32 %v
}
define void @set1363(i32 %v) {
  store i32 %v, ptr @g1363, align 4
  ret void
}
define i32 @get1363() {
  %v = load i32, ptr @g1363, align 4
  ret i32 %v
}
define void @set1364(i32 %v) {
  store i32 %v, ptr @g1364, align 4
  ret void
}
define i32 @get1364() {
  %v = load i32, ptr @g1364, align 4
  ret i32 %v
}
define void @set1365(i32 %v) {
  store i32 %v, ptr @g1365, align 4
  ret void
}
define i32 @get1365() {
  %v = load i32, ptr @g1365, align 4
  ret i32 %v
}
define void @set1366(i32 %v) {
  store i32 %v, ptr @g1366, align 4
  ret void
}
define i32 @get1366() {
  %v = load i32, ptr @g1366, align 4
  ret i32 %v
}
define void @set1367(i32 %v) {
  store i32 %v, ptr @g1367, align 4
  ret void
}
define i32 @get1367() {
  %v = load i32, ptr @g1367, align 4
  ret i32 %v
}
define void @set1368(i32 %v) {
  store i32 %v, ptr @g1368, align 4
  ret void
}
define i32 @get1368() {
  %v = load i32, ptr @g1368, align 4
  ret i32 %v
}
define void @set1369(i32 %v) {
  store i32 %v, ptr @g1369, align 4
  ret void
}
define i32 @get1369() {
  %v = load i32, ptr @g1369, align 4
  ret i32 %v
}
define void @set1370(i32 %v) {
  store i32 %v, ptr @g1370, align 4
  ret void
}
define i32 @get1370() {
  %v = load i32, ptr @g1370, align 4
  ret i32 %v
}
define void @set1371(i32 %v) {
  store i32 %v, ptr @g1371, align 4
  ret void
}
define i32 @get1371() {
  %v = load i32, ptr @g1371, align 4
  ret i32 %v
}
define void @set1372(i32 %v) {
  store i32 %v, ptr @g1372, align 4
  ret void
}
define i32 @get1372() {
  %v = load i32, ptr @g1372, align 4
  ret i32 %v
}
define void @set1373(i32 %v) {
  store i32 %v, ptr @g1373, align 4
  ret void
}
define i32 @get1373() {
  %v = load i32, ptr @g1373, align 4
  ret i32 %v
}
define void @set1374(i32 %v) {
  store i32 %v, ptr @g1374, align 4
  ret void
}
define i32 @get1374() {
  %v = load i32, ptr @g1374, align 4
  ret i32 %v
}
define void @set1375(i32 %v) {
  store i32 %v, ptr @g1375, align 4
  ret void
}
define i32 @get1375() {
  %v = load i32, ptr @g1375, align 4
  ret i32 %v
}
define void @set1376(i32 %v) {
  store i32 %v, ptr @g1376, align 4
  ret void
}
define i32 @get1376() {
  %v = load i32, ptr @g1376, align 4
  ret i32 %v
}
define void @set1377(i32 %v) {
  store i32 %v, ptr @g1377, align 4
  ret void
}
define i32 @get1377() {
  %v = load i32, ptr @g1377, align 4
  ret i32 %v
}
define void @set1378(i32 %v) {
  store i32 %v, ptr @g1378, align 4
  ret void
}
define i32 @get1378() {
  %v = load i32, ptr @g1378, align 4
  ret i32 %v
}
define void @set1379(i32 %v) {
  store i32 %v, ptr @g1379, align 4
  ret void
}
define i32 @get1379() {
  %v = load i32, ptr @g1379, align 4
  ret i32 %v
}
define void @set1380(i32 %v) {
  store i32 %v, ptr @g1380, align 4
  ret void
}
define i32 @get1380() {
  %v = load i32, ptr @g1380, align 4
  ret i32 %v
}
define void @set1381(i32 %v) {
  store i32 %v, ptr @g1381, align 4
  ret void
}
define i32 @get1381() {
  %v = load i32, ptr @g1381, align 4
  ret i32 %v
}
define void @set1382(i32 %v) {
  store i32 %v, ptr @g1382, align 4
  ret void
}
define i32 @get1382() {
  %v = load i32, ptr @g1382, align 4
  ret i32 %v
}
define void @set1383(i32 %v) {
  store i32 %v, ptr @g1383, align 4
  ret void
}
define i32 @get1383() {
  %v = load i32, ptr @g1383, align 4
  ret i32 %v
}
define void @set1384(i32 %v) {
  store i32 %v, ptr @g1384, align 4
  ret void
}
define i32 @get1384() {
  %v = load i32, ptr @g1384, align 4
  ret i32 %v
}
define void @set1385(i32 %v) {
  store i32 %v, ptr @g1385, align 4
  ret void
}
define i32 @get1385() {
  %v = load i32, ptr @g1385, align 4
  ret i32 %v
}
define void @set1386(i32 %v) {
  store i32 %v, ptr @g1386, align 4
  ret void
}
define i32 @get1386() {
  %v = load i32, ptr @g1386, align 4
  ret i32 %v
}
define void @set1387(i32 %v) {
  store i32 %v, ptr @g1387, align 4
  ret void
}
define i32 @get1387() {
  %v = load i32, ptr @g1387, align 4
  ret i32 %v
}
define void @set1388(i32 %v) {
  store i32 %v, ptr @g1388, align 4
  ret void
}
define i32 @get1388() {
  %v = load i32, ptr @g1388, align 4
  ret i32 %v
}
define void @set1389(i32 %v) {
  store i32 %v, ptr @g1389, align 4
  ret void
}
define i32 @get1389() {
  %v = load i32, ptr @g1389, align 4
  ret i32 %v
}
define void @set1390(i32 %v) {
  store i32 %v, ptr @g1390, align 4
  ret void
}
define i32 @get1390() {
  %v = load i32, ptr @g1390, align 4
  ret i32 %v
}
define void @set1391(i32 %v) {
  store i32 %v, ptr @g1391, align 4
  ret void
}
define i32 @get1391() {
  %v = load i32, ptr @g1391, align 4
  ret i32 %v
}
define void @set1392(i32 %v) {
  store i32 %v, ptr @g1392, align 4
  ret void
}
define i32 @get1392() {
  %v = load i32, ptr @g1392, align 4
  ret i32 %v
}
define void @set1393(i32 %v) {
  store i32 %v, ptr @g1393, align 4
  ret void
}
define i32 @get1393() {
  %v = load i32, ptr @g1393, align 4
  ret i32 %v
}
define void @set1394(i32 %v) {
  store i32 %v, ptr @g1394, align 4
  ret void
}
define i32 @get1394() {
  %v = load i32, ptr @g1394, align 4
  ret i32 %v
}
define void @set1395(i32 %v) {
  store i32 %v, ptr @g1395, align 4
  ret void
}
define i32 @get1395() {
  %v = load i32, ptr @g1395, align 4
  ret i32 %v
}
define void @set1396(i32 %v) {
  store i32 %v, ptr @g1396, align 4
  ret void
}
define i32 @get1396() {
  %v = load i32, ptr @g1396, align 4
  ret i32 %v
}
define void @set1397(i32 %v) {
  store i32 %v, ptr @g1397, align 4
  ret void
}
define i32 @get1397() {
  %v = load i32, ptr @g1397, align 4
  ret i32 %v
}
define void @set1398(i32 %v) {
  store i32 %v, ptr @g1398, align 4
  ret void
}
define i32 @get1398() {
  %v = load i32, ptr @g1398, align 4
  ret i32 %v
}
define void @set1399(i32 %v) {
  store i32 %v, ptr @g1399, align 4
  ret void
}
define i32 @get1399() {
  %v = load i32, ptr @g1399, align 4
  ret i32 %v
}
define void @set1400(i32 %v) {
  store i32 %v, ptr @g1400, align 4
  ret void
}
define i32 @get1400() {
  %v = load i32, ptr @g1400, align 4
  ret i32 %v
}
define void @set1401(i32 %v) {
  store i32 %v, ptr @g1401, align 4
  ret void
}
define i32 @get1401() {
  %v = load i32, ptr @g1401, align 4
  ret i32 %v
}
define void @set1402(i32 %v) {
  store i32 %v, ptr @g1402, align 4
  ret void
}
define i32 @get1402() {
  %v = load i32, ptr @g1402, align 4
  ret i32 %v
}
define void @set1403(i32 %v) {
  store i32 %v, ptr @g1403, align 4
  ret void
}
define i32 @get1403() {
  %v = load i32, ptr @g1403, align 4
  ret i32 %v
}
define void @set1404(i32 %v) {
  store i32 %v, ptr @g1404, align 4
  ret void
}
define i32 @get1404() {
  %v = load i32, ptr @g1404, align 4
  ret i32 %v
}
define void @set1405(i32 %v) {
  store i32 %v, ptr @g1405, align 4
  ret void
}
define i32 @get1405() {
  %v = load i32, ptr @g1405, align 4
  ret i32 %v
}
define void @set1406(i32 %v) {
  store i32 %v, ptr @g1406, align 4
  ret void
}
define i32 @get1406() {
  %v = load i32, ptr @g1406, align 4
  ret i32 %v
}
define void @set1407(i32 %v) {
  store i32 %v, ptr @g1407, align 4
  ret void
}
define i32 @get1407() {
  %v = load i32, ptr @g1407, align 4
  ret i32 %v
}
define void @set1408(i32 %v) {
  store i32 %v, ptr @g1408, align 4
  ret void
}
define i32 @get1408() {
  %v = load i32, ptr @g1408, align 4
  ret i32 %v
}
define void @set1409(i32 %v) {
  store i32 %v, ptr @g1409, align 4
  ret void
}
define i32 @get1409() {
  %v = load i32, ptr @g1409, align 4
  ret i32 %v
}
define void @set1410(i32 %v) {
  store i32 %v, ptr @g1410, align 4
  ret void
}
define i32 @get1410() {
  %v = load i32, ptr @g1410, align 4
  ret i32 %v
}
define void @set1411(i32 %v) {
  store i32 %v, ptr @g1411, align 4
  ret void
}
define i32 @get1411() {
  %v = load i32, ptr @g1411, align 4
  ret i32 %v
}
define void @set1412(i32 %v) {
  store i32 %v, ptr @g1412, align 4
  ret void
}
define i32 @get1412() {
  %v = load i32, ptr @g1412, align 4
  ret i32 %v
}
define void @set1413(i32 %v) {
  store i32 %v, ptr @g1413, align 4
  ret void
}
define i32 @get1413() {
  %v = load i32, ptr @g1413, align 4
  ret i32 %v
}
define void @set1414(i32 %v) {
  store i32 %v, ptr @g1414, align 4
  ret void
}
define i32 @get1414() {
  %v = load i32, ptr @g1414, align 4
  ret i32 %v
}
define void @set1415(i32 %v) {
  store i32 %v, ptr @g1415, align 4
  ret void
}
define i32 @get1415() {
  %v = load i32, ptr @g1415, align 4
  ret i32 %v
}
define void @set1416(i32 %v) {
  store i32 %v, ptr @g1416, align 4
  ret void
}
define i32 @get1416() {
  %v = load i32, ptr @g1416, align 4
  ret i32 %v
}
define void @set1417(i32 %v) {
  store i32 %v, ptr @g1417, align 4
  ret void
}
define i32 @get1417() {
  %v = load i32, ptr @g1417, align 4
  ret i32 %v
}
define void @set1418(i32 %v) {
  store i32 %v, ptr @g1418, align 4
  ret void
}
define i32 @get1418() {
  %v = load i32, ptr @g1418, align 4
  ret i32 %v
}
define void @set1419(i32 %v) {
  store i32 %v, ptr @g1419, align 4
  ret void
}
define i32 @get1419() {
  %v = load i32, ptr @g1419, align 4
  ret i32 %v
}
define void @set1420(i32 %v) {
  store i32 %v, ptr @g1420, align 4
  ret void
}
define i32 @get1420() {
  %v = load i32, ptr @g1420, align 4
  ret i32 %v
}
define void @set1421(i32 %v) {
  store i32 %v, ptr @g1421, align 4
  ret void
}
define i32 @get1421() {
  %v = load i32, ptr @g1421, align 4
  ret i32 %v
}
define void @set1422(i32 %v) {
  store i32 %v, ptr @g1422, align 4
  ret void
}
define i32 @get1422() {
  %v = load i32, ptr @g1422, align 4
  ret i32 %v
}
define void @set1423(i32 %v) {
  store i32 %v, ptr @g1423, align 4
  ret void
}
define i32 @get1423() {
  %v = load i32, ptr @g1423, align 4
  ret i32 %v
}
define void @set1424(i32 %v) {
  store i32 %v, ptr @g1424, align 4
  ret void
}
define i32 @get1424() {
  %v = load i32, ptr @g1424, align 4
  ret i32 %v
}
define void @set1425(i32 %v) {
  store i32 %v, ptr @g1425, align 4
  ret void
}
define i32 @get1425() {
  %v = load i32, ptr @g1425, align 4
  ret i32 %v
}
define void @set1426(i32 %v) {
  store i32 %v, ptr @g1426, align 4
  ret void
}
define i32 @get1426() {
  %v = load i32, ptr @g1426, align 4
  ret i32 %v
}
define void @set1427(i32 %v) {
  store i32 %v, ptr @g1427, align 4
  ret void
}
define i32 @get1427() {
  %v = load i32, ptr @g1427, align 4
  ret i32 %v
}
define void @set1428(i32 %v) {
  store i32 %v, ptr @g1428, align 4
  ret void
}
define i32 @get1428() {
  %v = load i32, ptr @g1428, align 4
  ret i32 %v
}
define void @set1429(i32 %v) {
  store i32 %v, ptr @g1429, align 4
  ret void
}
define i32 @get1429() {
  %v = load i32, ptr @g1429, align 4
  ret i32 %v
}
define void @set1430(i32 %v) {
  store i32 %v, ptr @g1430, align 4
  ret void
}
define i32 @get1430() {
  %v = load i32, ptr @g1430, align 4
  ret i32 %v
}
define void @set1431(i32 %v) {
  store i32 %v, ptr @g1431, align 4
  ret void
}
define i32 @get1431() {
  %v = load i32, ptr @g1431, align 4
  ret i32 %v
}
define void @set1432(i32 %v) {
  store i32 %v, ptr @g1432, align 4
  ret void
}
define i32 @get1432() {
  %v = load i32, ptr @g1432, align 4
  ret i32 %v
}
define void @set1433(i32 %v) {
  store i32 %v, ptr @g1433, align 4
  ret void
}
define i32 @get1433() {
  %v = load i32, ptr @g1433, align 4
  ret i32 %v
}
define void @set1434(i32 %v) {
  store i32 %v, ptr @g1434, align 4
  ret void
}
define i32 @get1434() {
  %v = load i32, ptr @g1434, align 4
  ret i32 %v
}
define void @set1435(i32 %v) {
  store i32 %v, ptr @g1435, align 4
  ret void
}
define i32 @get1435() {
  %v = load i32, ptr @g1435, align 4
  ret i32 %v
}
define void @set1436(i32 %v) {
  store i32 %v, ptr @g1436, align 4
  ret void
}
define i32 @get1436() {
  %v = load i32, ptr @g1436, align 4
  ret i32 %v
}
define void @set1437(i32 %v) {
  store i32 %v, ptr @g1437, align 4
  ret void
}
define i32 @get1437() {
  %v = load i32, ptr @g1437, align 4
  ret i32 %v
}
define void @set1438(i32 %v) {
  store i32 %v, ptr @g1438, align 4
  ret void
}
define i32 @get1438() {
  %v = load i32, ptr @g1438, align 4
  ret i32 %v
}
define void @set1439(i32 %v) {
  store i32 %v, ptr @g1439, align 4
  ret void
}
define i32 @get1439() {
  %v = load i32, ptr @g1439, align 4
  ret i32 %v
}
define void @set1440(i32 %v) {
  store i32 %v, ptr @g1440, align 4
  ret void
}
define i32 @get1440() {
  %v = load i32, ptr @g1440, align 4
  ret i32 %v
}
define void @set1441(i32 %v) {
  store i32 %v, ptr @g1441, align 4
  ret void
}
define i32 @get1441() {
  %v = load i32, ptr @g1441, align 4
  ret i32 %v
}
define void @set1442(i32 %v) {
  store i32 %v, ptr @g1442, align 4
  ret void
}
define i32 @get1442() {
  %v = load i32, ptr @g1442, align 4
  ret i32 %v
}
define void @set1443(i32 %v) {
  store i32 %v, ptr @g1443, align 4
  ret void
}
define i32 @get1443() {
  %v = load i32, ptr @g1443, align 4
  ret i32 %v
}
define void @set1444(i32 %v) {
  store i32 %v, ptr @g1444, align 4
  ret void
}
define i32 @get1444() {
  %v = load i32, ptr @g1444, align 4
  ret i32 %v
}
define void @set1445(i32 %v) {
  store i32 %v, ptr @g1445, align 4
  ret void
}
define i32 @get1445() {
  %v = load i32, ptr @g1445, align 4
  ret i32 %v
}
define void @set1446(i32 %v) {
  store i32 %v, ptr @g1446, align 4
  ret void
}
define i32 @get1446() {
  %v = load i32, ptr @g1446, align 4
  ret i32 %v
}
define void @set1447(i32 %v) {
  store i32 %v, ptr @g1447, align 4
  ret void
}
define i32 @get1447() {
  %v = load i32, ptr @g1447, align 4
  ret i32 %v
}
define void @set1448(i32 %v) {
  store i32 %v, ptr @g1448, align 4
  ret void
}
define i32 @get1448() {
  %v = load i32, ptr @g1448, align 4
  ret i32 %v
}
define void @set1449(i32 %v) {
  store i32 %v, ptr @g1449, align 4
  ret void
}
define i32 @get1449() {
  %v = load i32, ptr @g1449, align 4
  ret i32 %v
}
define void @set1450(i32 %v) {
  store i32 %v, ptr @g1450, align 4
  ret void
}
define i32 @get1450() {
  %v = load i32, ptr @g1450, align 4
  ret i32 %v
}
define void @set1451(i32 %v) {
  store i32 %v, ptr @g1451, align 4
  ret void
}
define i32 @get1451() {
  %v = load i32, ptr @g1451, align 4
  ret i32 %v
}
define void @set1452(i32 %v) {
  store i32 %v, ptr @g1452, align 4
  ret void
}
define i32 @get1452() {
  %v = load i32, ptr @g1452, align 4
  ret i32 %v
}
define void @set1453(i32 %v) {
  store i32 %v, ptr @g1453, align 4
  ret void
}
define i32 @get1453() {
  %v = load i32, ptr @g1453, align 4
  ret i32 %v
}
define void @set1454(i32 %v) {
  store i32 %v, ptr @g1454, align 4
  ret void
}
define i32 @get1454() {
  %v = load i32, ptr @g1454, align 4
  ret i32 %v
}
define void @set1455(i32 %v) {
  store i32 %v, ptr @g1455, align 4
  ret void
}
define i32 @get1455() {
  %v = load i32, ptr @g1455, align 4
  ret i32 %v
}
define void @set1456(i32 %v) {
  store i32 %v, ptr @g1456, align 4
  ret void
}
define i32 @get1456() {
  %v = load i32, ptr @g1456, align 4
  ret i32 %v
}
define void @set1457(i32 %v) {
  store i32 %v, ptr @g1457, align 4
  ret void
}
define i32 @get1457() {
  %v = load i32, ptr @g1457, align 4
  ret i32 %v
}
define void @set1458(i32 %v) {
  store i32 %v, ptr @g1458, align 4
  ret void
}
define i32 @get1458() {
  %v = load i32, ptr @g1458, align 4
  ret i32 %v
}
define void @set1459(i32 %v) {
  store i32 %v, ptr @g1459, align 4
  ret void
}
define i32 @get1459() {
  %v = load i32, ptr @g1459, align 4
  ret i32 %v
}
define void @set1460(i32 %v) {
  store i32 %v, ptr @g1460, align 4
  ret void
}
define i32 @get1460() {
  %v = load i32, ptr @g1460, align 4
  ret i32 %v
}
define void @set1461(i32 %v) {
  store i32 %v, ptr @g1461, align 4
  ret void
}
define i32 @get1461() {
  %v = load i32, ptr @g1461, align 4
  ret i32 %v
}
define void @set1462(i32 %v) {
  store i32 %v, ptr @g1462, align 4
  ret void
}
define i32 @get1462() {
  %v = load i32, ptr @g1462, align 4
  ret i32 %v
}
define void @set1463(i32 %v) {
  store i32 %v, ptr @g1463, align 4
  ret void
}
define i32 @get1463() {
  %v = load i32, ptr @g1463, align 4
  ret i32 %v
}
define void @set1464(i32 %v) {
  store i32 %v, ptr @g1464, align 4
  ret void
}
define i32 @get1464() {
  %v = load i32, ptr @g1464, align 4
  ret i32 %v
}
define void @set1465(i32 %v) {
  store i32 %v, ptr @g1465, align 4
  ret void
}
define i32 @get1465() {
  %v = load i32, ptr @g1465, align 4
  ret i32 %v
}
define void @set1466(i32 %v) {
  store i32 %v, ptr @g1466, align 4
  ret void
}
define i32 @get1466() {
  %v = load i32, ptr @g1466, align 4
  ret i32 %v
}
define void @set1467(i32 %v) {
  store i32 %v, ptr @g1467, align 4
  ret void
}
define i32 @get1467() {
  %v = load i32, ptr @g1467, align 4
  ret i32 %v
}
define void @set1468(i32 %v) {
  store i32 %v, ptr @g1468, align 4
  ret void
}
define i32 @get1468() {
  %v = load i32, ptr @g1468, align 4
  ret i32 %v
}
define void @set1469(i32 %v) {
  store i32 %v, ptr @g1469, align 4
  ret void
}
define i32 @get1469() {
  %v = load i32, ptr @g1469, align 4
  ret i32 %v
}
define void @set1470(i32 %v) {
  store i32 %v, ptr @g1470, align 4
  ret void
}
define i32 @get1470() {
  %v = load i32, ptr @g1470, align 4
  ret i32 %v
}
define void @set1471(i32 %v) {
  store i32 %v, ptr @g1471, align 4
  ret void
}
define i32 @get1471() {
  %v = load i32, ptr @g1471, align 4
  ret i32 %v
}
define void @set1472(i32 %v) {
  store i32 %v, ptr @g1472, align 4
  ret void
}
define i32 @get1472() {
  %v = load i32, ptr @g1472, align 4
  ret i32 %v
}
define void @set1473(i32 %v) {
  store i32 %v, ptr @g1473, align 4
  ret void
}
define i32 @get1473() {
  %v = load i32, ptr @g1473, align 4
  ret i32 %v
}
define void @set1474(i32 %v) {
  store i32 %v, ptr @g1474, align 4
  ret void
}
define i32 @get1474() {
  %v = load i32, ptr @g1474, align 4
  ret i32 %v
}
define void @set1475(i32 %v) {
  store i32 %v, ptr @g1475, align 4
  ret void
}
define i32 @get1475() {
  %v = load i32, ptr @g1475, align 4
  ret i32 %v
}
define void @set1476(i32 %v) {
  store i32 %v, ptr @g1476, align 4
  ret void
}
define i32 @get1476() {
  %v = load i32, ptr @g1476, align 4
  ret i32 %v
}
define void @set1477(i32 %v) {
  store i32 %v, ptr @g1477, align 4
  ret void
}
define i32 @get1477() {
  %v = load i32, ptr @g1477, align 4
  ret i32 %v
}
define void @set1478(i32 %v) {
  store i32 %v, ptr @g1478, align 4
  ret void
}
define i32 @get1478() {
  %v = load i32, ptr @g1478, align 4
  ret i32 %v
}
define void @set1479(i32 %v) {
  store i32 %v, ptr @g1479, align 4
  ret void
}
define i32 @get1479() {
  %v = load i32, ptr @g1479, align 4
  ret i32 %v
}
define void @set1480(i32 %v) {
  store i32 %v, ptr @g1480, align 4
  ret void
}
define i32 @get1480() {
  %v = load i32, ptr @g1480, align 4
  ret i32 %v
}
define void @set1481(i32 %v) {
  store i32 %v, ptr @g1481, align 4
  ret void
}
define i32 @get1481() {
  %v = load i32, ptr @g1481, align 4
  ret i32 %v
}
define void @set1482(i32 %v) {
  store i32 %v, ptr @g1482, align 4
  ret void
}
define i32 @get1482() {
  %v = load i32, ptr @g1482, align 4
  ret i32 %v
}
define void @set1483(i32 %v) {
  store i32 %v, ptr @g1483, align 4
  ret void
}
define i32 @get1483() {
  %v = load i32, ptr @g1483, align 4
  ret i32 %v
}
define void @set1484(i32 %v) {
  store i32 %v, ptr @g1484, align 4
  ret void
}
define i32 @get1484() {
  %v = load i32, ptr @g1484, align 4
  ret i32 %v
}
define void @set1485(i32 %v) {
  store i32 %v, ptr @g1485, align 4
  ret void
}
define i32 @get1485() {
  %v = load i32, ptr @g1485, align 4
  ret i32 %v
}
define void @set1486(i32 %v) {
  store i32 %v, ptr @g1486, align 4
  ret void
}
define i32 @get1486() {
  %v = load i32, ptr @g1486, align 4
  ret i32 %v
}
define void @set1487(i32 %v) {
  store i32 %v, ptr @g1487, align 4
  ret void
}
define i32 @get1487() {
  %v = load i32, ptr @g1487, align 4
  ret i32 %v
}
define void @set1488(i32 %v) {
  store i32 %v, ptr @g1488, align 4
  ret void
}
define i32 @get1488() {
  %v = load i32, ptr @g1488, align 4
  ret i32 %v
}
define void @set1489(i32 %v) {
  store i32 %v, ptr @g1489, align 4
  ret void
}
define i32 @get1489() {
  %v = load i32, ptr @g1489, align 4
  ret i32 %v
}
define void @set1490(i32 %v) {
  store i32 %v, ptr @g1490, align 4
  ret void
}
define i32 @get1490() {
  %v = load i32, ptr @g1490, align 4
  ret i32 %v
}
define void @set1491(i32 %v) {
  store i32 %v, ptr @g1491, align 4
  ret void
}
define i32 @get1491() {
  %v = load i32, ptr @g1491, align 4
  ret i32 %v
}
define void @set1492(i32 %v) {
  store i32 %v, ptr @g1492, align 4
  ret void
}
define i32 @get1492() {
  %v = load i32, ptr @g1492, align 4
  ret i32 %v
}
define void @set1493(i32 %v) {
  store i32 %v, ptr @g1493, align 4
  ret void
}
define i32 @get1493() {
  %v = load i32, ptr @g1493, align 4
  ret i32 %v
}
define void @set1494(i32 %v) {
  store i32 %v, ptr @g1494, align 4
  ret void
}
define i32 @get1494() {
  %v = load i32, ptr @g1494, align 4
  ret i32 %v
}
define void @set1495(i32 %v) {
  store i32 %v, ptr @g1495, align 4
  ret void
}
define i32 @get1495() {
  %v = load i32, ptr @g1495, align 4
  ret i32 %v
}
define void @set1496(i32 %v) {
  store i32 %v, ptr @g1496, align 4
  ret void
}
define i32 @get1496() {
  %v = load i32, ptr @g1496, align 4
  ret i32 %v
}
define void @set1497(i32 %v) {
  store i32 %v, ptr @g1497, align 4
  ret void
}
define i32 @get1497() {
  %v = load i32, ptr @g1497, align 4
  ret i32 %v
}
define void @set1498(i32 %v) {
  store i32 %v, ptr @g1498, align 4
  ret void
}
define i32 @get1498() {
  %v = load i32, ptr @g1498, align 4
  ret i32 %v
}
define void @set1499(i32 %v) {
  store i32 %v, ptr @g1499, align 4
  ret void
}
define i32 @get1499() {
  %v = load i32, ptr @g1499, align 4
  ret i32 %v
}
define void @set1500(i32 %v) {
  store i32 %v, ptr @g1500, align 4
  ret void
}
define i32 @get1500() {
  %v = load i32, ptr @g1500, align 4
  ret i32 %v
}
define void @set1501(i32 %v) {
  store i32 %v, ptr @g1501, align 4
  ret void
}
define i32 @get1501() {
  %v = load i32, ptr @g1501, align 4
  ret i32 %v
}
define void @set1502(i32 %v) {
  store i32 %v, ptr @g1502, align 4
  ret void
}
define i32 @get1502() {
  %v = load i32, ptr @g1502, align 4
  ret i32 %v
}
define void @set1503(i32 %v) {
  store i32 %v, ptr @g1503, align 4
  ret void
}
define i32 @get1503() {
  %v = load i32, ptr @g1503, align 4
  ret i32 %v
}
define void @set1504(i32 %v) {
  store i32 %v, ptr @g1504, align 4
  ret void
}
define i32 @get1504() {
  %v = load i32, ptr @g1504, align 4
  ret i32 %v
}
define void @set1505(i32 %v) {
  store i32 %v, ptr @g1505, align 4
  ret void
}
define i32 @get1505() {
  %v = load i32, ptr @g1505, align 4
  ret i32 %v
}
define void @set1506(i32 %v) {
  store i32 %v, ptr @g1506, align 4
  ret void
}
define i32 @get1506() {
  %v = load i32, ptr @g1506, align 4
  ret i32 %v
}
define void @set1507(i32 %v) {
  store i32 %v, ptr @g1507, align 4
  ret void
}
define i32 @get1507() {
  %v = load i32, ptr @g1507, align 4
  ret i32 %v
}
define void @set1508(i32 %v) {
  store i32 %v, ptr @g1508, align 4
  ret void
}
define i32 @get1508() {
  %v = load i32, ptr @g1508, align 4
  ret i32 %v
}
define void @set1509(i32 %v) {
  store i32 %v, ptr @g1509, align 4
  ret void
}
define i32 @get1509() {
  %v = load i32, ptr @g1509, align 4
  ret i32 %v
}
define void @set1510(i32 %v) {
  store i32 %v, ptr @g1510, align 4
  ret void
}
define i32 @get1510() {
  %v = load i32, ptr @g1510, align 4
  ret i32 %v
}
define void @set1511(i32 %v) {
  store i32 %v, ptr @g1511, align 4
  ret void
}
define i32 @get1511() {
  %v = load i32, ptr @g1511, align 4
  ret i32 %v
}
define void @set1512(i32 %v) {
  store i32 %v, ptr @g1512, align 4
  ret void
}
define i32 @get1512() {
  %v = load i32, ptr @g1512, align 4
  ret i32 %v
}
define void @set1513(i32 %v) {
  store i32 %v, ptr @g1513, align 4
  ret void
}
define i32 @get1513() {
  %v = load i32, ptr @g1513, align 4
  ret i32 %v
}
define void @set1514(i32 %v) {
  store i32 %v, ptr @g1514, align 4
  ret void
}
define i32 @get1514() {
  %v = load i32, ptr @g1514, align 4
  ret i32 %v
}
define void @set1515(i32 %v) {
  store i32 %v, ptr @g1515, align 4
  ret void
}
define i32 @get1515() {
  %v = load i32, ptr @g1515, align 4
  ret i32 %v
}
define void @set1516(i32 %v) {
  store i32 %v, ptr @g1516, align 4
  ret void
}
define i32 @get1516() {
  %v = load i32, ptr @g1516, align 4
  ret i32 %v
}
define void @set1517(i32 %v) {
  store i32 %v, ptr @g1517, align 4
  ret void
}
define i32 @get1517() {
  %v = load i32, ptr @g1517, align 4
  ret i32 %v
}
define void @set1518(i32 %v) {
  store i32 %v, ptr @g1518, align 4
  ret void
}
define i32 @get1518() {
  %v = load i32, ptr @g1518, align 4
  ret i32 %v
}
define void @set1519(i32 %v) {
  store i32 %v, ptr @g1519, align 4
  ret void
}
define i32 @get1519() {
  %v = load i32, ptr @g1519, align 4
  ret i32 %v
}
define void @set1520(i32 %v) {
  store i32 %v, ptr @g1520, align 4
  ret void
}
define i32 @get1520() {
  %v = load i32, ptr @g1520, align 4
  ret i32 %v
}
define void @set1521(i32 %v) {
  store i32 %v, ptr @g1521, align 4
  ret void
}
define i32 @get1521() {
  %v = load i32, ptr @g1521, align 4
  ret i32 %v
}
define void @set1522(i32 %v) {
  store i32 %v, ptr @g1522, align 4
  ret void
}
define i32 @get1522() {
  %v = load i32, ptr @g1522, align 4
  ret i32 %v
}
define void @set1523(i32 %v) {
  store i32 %v, ptr @g1523, align 4
  ret void
}
define i32 @get1523() {
  %v = load i32, ptr @g1523, align 4
  ret i32 %v
}
define void @set1524(i32 %v) {
  store i32 %v, ptr @g1524, align 4
  ret void
}
define i32 @get1524() {
  %v = load i32, ptr @g1524, align 4
  ret i32 %v
}
define void @set1525(i32 %v) {
  store i32 %v, ptr @g1525, align 4
  ret void
}
define i32 @get1525() {
  %v = load i32, ptr @g1525, align 4
  ret i32 %v
}
define void @set1526(i32 %v) {
  store i32 %v, ptr @g1526, align 4
  ret void
}
define i32 @get1526() {
  %v = load i32, ptr @g1526, align 4
  ret i32 %v
}
define void @set1527(i32 %v) {
  store i32 %v, ptr @g1527, align 4
  ret void
}
define i32 @get1527() {
  %v = load i32, ptr @g1527, align 4
  ret i32 %v
}
define void @set1528(i32 %v) {
  store i32 %v, ptr @g1528, align 4
  ret void
}
define i32 @get1528() {
  %v = load i32, ptr @g1528, align 4
  ret i32 %v
}
define void @set1529(i32 %v) {
  store i32 %v, ptr @g1529, align 4
  ret void
}
define i32 @get1529() {
  %v = load i32, ptr @g1529, align 4
  ret i32 %v
}
define void @set1530(i32 %v) {
  store i32 %v, ptr @g1530, align 4
  ret void
}
define i32 @get1530() {
  %v = load i32, ptr @g1530, align 4
  ret i32 %v
}
define void @set1531(i32 %v) {
  store i32 %v, ptr @g1531, align 4
  ret void
}
define i32 @get1531() {
  %v = load i32, ptr @g1531, align 4
  ret i32 %v
}
define void @set1532(i32 %v) {
  store i32 %v, ptr @g1532, align 4
  ret void
}
define i32 @get1532() {
  %v = load i32, ptr @g1532, align 4
  ret i32 %v
}
define void @set1533(i32 %v) {
  store i32 %v, ptr @g1533, align 4
  ret void
}
define i32 @get1533() {
  %v = load i32, ptr @g1533, align 4
  ret i32 %v
}
define void @set1534(i32 %v) {
  store i32 %v, ptr @g1534, align 4
  ret void
}
define i32 @get1534() {
  %v = load i32, ptr @g1534, align 4
  ret i32 %v
}
define void @set1535(i32 %v) {
  store i32 %v, ptr @g1535, align 4
  ret void
}
define i32 @get1535() {
  %v = load i32, ptr @g1535, align 4
  ret i32 %v
}
define void @set1536(i32 %v) {
  store i32 %v, ptr @g1536, align 4
  ret void
}
define i32 @get1536() {
  %v = load i32, ptr @g1536, align 4
  ret i32 %v
}
define void @set1537(i32 %v) {
  store i32 %v, ptr @g1537, align 4
  ret void
}
define i32 @get1537() {
  %v = load i32, ptr @g1537, align 4
  ret i32 %v
}
define void @set1538(i32 %v) {
  store i32 %v, ptr @g1538, align 4
  ret void
}
define i32 @get1538() {
  %v = load i32, ptr @g1538, align 4
  ret i32 %v
}
define void @set1539(i32 %v) {
  store i32 %v, ptr @g1539, align 4
  ret void
}
define i32 @get1539() {
  %v = load i32, ptr @g1539, align 4
  ret i32 %v
}
define void @set1540(i32 %v) {
  store i32 %v, ptr @g1540, align 4
  ret void
}
define i32 @get1540() {
  %v = load i32, ptr @g1540, align 4
  ret i32 %v
}
define void @set1541(i32 %v) {
  store i32 %v, ptr @g1541, align 4
  ret void
}
define i32 @get1541() {
  %v = load i32, ptr @g1541, align 4
  ret i32 %v
}
define void @set1542(i32 %v) {
  store i32 %v, ptr @g1542, align 4
  ret void
}
define i32 @get1542() {
  %v = load i32, ptr @g1542, align 4
  ret i32 %v
}
define void @set1543(i32 %v) {
  store i32 %v, ptr @g1543, align 4
  ret void
}
define i32 @get1543() {
  %v = load i32, ptr @g1543, align 4
  ret i32 %v
}
define void @set1544(i32 %v) {
  store i32 %v, ptr @g1544, align 4
  ret void
}
define i32 @get1544() {
  %v = load i32, ptr @g1544, align 4
  ret i32 %v
}
define void @set1545(i32 %v) {
  store i32 %v, ptr @g1545, align 4
  ret void
}
define i32 @get1545() {
  %v = load i32, ptr @g1545, align 4
  ret i32 %v
}
define void @set1546(i32 %v) {
  store i32 %v, ptr @g1546, align 4
  ret void
}
define i32 @get1546() {
  %v = load i32, ptr @g1546, align 4
  ret i32 %v
}
define void @set1547(i32 %v) {
  store i32 %v, ptr @g1547, align 4
  ret void
}
define i32 @get1547() {
  %v = load i32, ptr @g1547, align 4
  ret i32 %v
}
define void @set1548(i32 %v) {
  store i32 %v, ptr @g1548, align 4
  ret void
}
define i32 @get1548() {
  %v = load i32, ptr @g1548, align 4
  ret i32 %v
}
define void @set1549(i32 %v) {
  store i32 %v, ptr @g1549, align 4
  ret void
}
define i32 @get1549() {
  %v = load i32, ptr @g1549, align 4
  ret i32 %v
}
define void @set1550(i32 %v) {
  store i32 %v, ptr @g1550, align 4
  ret void
}
define i32 @get1550() {
  %v = load i32, ptr @g1550, align 4
  ret i32 %v
}
define void @set1551(i32 %v) {
  store i32 %v, ptr @g1551, align 4
  ret void
}
define i32 @get1551() {
  %v = load i32, ptr @g1551, align 4
  ret i32 %v
}
define void @set1552(i32 %v) {
  store i32 %v, ptr @g1552, align 4
  ret void
}
define i32 @get1552() {
  %v = load i32, ptr @g1552, align 4
  ret i32 %v
}
define void @set1553(i32 %v) {
  store i32 %v, ptr @g1553, align 4
  ret void
}
define i32 @get1553() {
  %v = load i32, ptr @g1553, align 4
  ret i32 %v
}
define void @set1554(i32 %v) {
  store i32 %v, ptr @g1554, align 4
  ret void
}
define i32 @get1554() {
  %v = load i32, ptr @g1554, align 4
  ret i32 %v
}
define void @set1555(i32 %v) {
  store i32 %v, ptr @g1555, align 4
  ret void
}
define i32 @get1555() {
  %v = load i32, ptr @g1555, align 4
  ret i32 %v
}
define void @set1556(i32 %v) {
  store i32 %v, ptr @g1556, align 4
  ret void
}
define i32 @get1556() {
  %v = load i32, ptr @g1556, align 4
  ret i32 %v
}
define void @set1557(i32 %v) {
  store i32 %v, ptr @g1557, align 4
  ret void
}
define i32 @get1557() {
  %v = load i32, ptr @g1557, align 4
  ret i32 %v
}
define void @set1558(i32 %v) {
  store i32 %v, ptr @g1558, align 4
  ret void
}
define i32 @get1558() {
  %v = load i32, ptr @g1558, align 4
  ret i32 %v
}
define void @set1559(i32 %v) {
  store i32 %v, ptr @g1559, align 4
  ret void
}
define i32 @get1559() {
  %v = load i32, ptr @g1559, align 4
  ret i32 %v
}
define void @set1560(i32 %v) {
  store i32 %v, ptr @g1560, align 4
  ret void
}
define i32 @get1560() {
  %v = load i32, ptr @g1560, align 4
  ret i32 %v
}
define void @set1561(i32 %v) {
  store i32 %v, ptr @g1561, align 4
  ret void
}
define i32 @get1561() {
  %v = load i32, ptr @g1561, align 4
  ret i32 %v
}
define void @set1562(i32 %v) {
  store i32 %v, ptr @g1562, align 4
  ret void
}
define i32 @get1562() {
  %v = load i32, ptr @g1562, align 4
  ret i32 %v
}
define void @set1563(i32 %v) {
  store i32 %v, ptr @g1563, align 4
  ret void
}
define i32 @get1563() {
  %v = load i32, ptr @g1563, align 4
  ret i32 %v
}
define void @set1564(i32 %v) {
  store i32 %v, ptr @g1564, align 4
  ret void
}
define i32 @get1564() {
  %v = load i32, ptr @g1564, align 4
  ret i32 %v
}
define void @set1565(i32 %v) {
  store i32 %v, ptr @g1565, align 4
  ret void
}
define i32 @get1565() {
  %v = load i32, ptr @g1565, align 4
  ret i32 %v
}
define void @set1566(i32 %v) {
  store i32 %v, ptr @g1566, align 4
  ret void
}
define i32 @get1566() {
  %v = load i32, ptr @g1566, align 4
  ret i32 %v
}
define void @set1567(i32 %v) {
  store i32 %v, ptr @g1567, align 4
  ret void
}
define i32 @get1567() {
  %v = load i32, ptr @g1567, align 4
  ret i32 %v
}
define void @set1568(i32 %v) {
  store i32 %v, ptr @g1568, align 4
  ret void
}
define i32 @get1568() {
  %v = load i32, ptr @g1568, align 4
  ret i32 %v
}
define void @set1569(i32 %v) {
  store i32 %v, ptr @g1569, align 4
  ret void
}
define i32 @get1569() {
  %v = load i32, ptr @g1569, align 4
  ret i32 %v
}
define void @set1570(i32 %v) {
  store i32 %v, ptr @g1570, align 4
  ret void
}
define i32 @get1570() {
  %v = load i32, ptr @g1570, align 4
  ret i32 %v
}
define void @set1571(i32 %v) {
  store i32 %v, ptr @g1571, align 4
  ret void
}
define i32 @get1571() {
  %v = load i32, ptr @g1571, align 4
  ret i32 %v
}
define void @set1572(i32 %v) {
  store i32 %v, ptr @g1572, align 4
  ret void
}
define i32 @get1572() {
  %v = load i32, ptr @g1572, align 4
  ret i32 %v
}
define void @set1573(i32 %v) {
  store i32 %v, ptr @g1573, align 4
  ret void
}
define i32 @get1573() {
  %v = load i32, ptr @g1573, align 4
  ret i32 %v
}
define void @set1574(i32 %v) {
  store i32 %v, ptr @g1574, align 4
  ret void
}
define i32 @get1574() {
  %v = load i32, ptr @g1574, align 4
  ret i32 %v
}
define void @set1575(i32 %v) {
  store i32 %v, ptr @g1575, align 4
  ret void
}
define i32 @get1575() {
  %v = load i32, ptr @g1575, align 4
  ret i32 %v
}
define void @set1576(i32 %v) {
  store i32 %v, ptr @g1576, align 4
  ret void
}
define i32 @get1576() {
  %v = load i32, ptr @g1576, align 4
  ret i32 %v
}
define void @set1577(i32 %v) {
  store i32 %v, ptr @g1577, align 4
  ret void
}
define i32 @get1577() {
  %v = load i32, ptr @g1577, align 4
  ret i32 %v
}
define void @set1578(i32 %v) {
  store i32 %v, ptr @g1578, align 4
  ret void
}
define i32 @get1578() {
  %v = load i32, ptr @g1578, align 4
  ret i32 %v
}
define void @set1579(i32 %v) {
  store i32 %v, ptr @g1579, align 4
  ret void
}
define i32 @get1579() {
  %v = load i32, ptr @g1579, align 4
  ret i32 %v
}
define void @set1580(i32 %v) {
  store i32 %v, ptr @g1580, align 4
  ret void
}
define i32 @get1580() {
  %v = load i32, ptr @g1580, align 4
  ret i32 %v
}
define void @set1581(i32 %v) {
  store i32 %v, ptr @g1581, align 4
  ret void
}
define i32 @get1581() {
  %v = load i32, ptr @g1581, align 4
  ret i32 %v
}
define void @set1582(i32 %v) {
  store i32 %v, ptr @g1582, align 4
  ret void
}
define i32 @get1582() {
  %v = load i32, ptr @g1582, align 4
  ret i32 %v
}
define void @set1583(i32 %v) {
  store i32 %v, ptr @g1583, align 4
  ret void
}
define i32 @get1583() {
  %v = load i32, ptr @g1583, align 4
  ret i32 %v
}
define void @set1584(i32 %v) {
  store i32 %v, ptr @g1584, align 4
  ret void
}
define i32 @get1584() {
  %v = load i32, ptr @g1584, align 4
  ret i32 %v
}
define void @set1585(i32 %v) {
  store i32 %v, ptr @g1585, align 4
  ret void
}
define i32 @get1585() {
  %v = load i32, ptr @g1585, align 4
  ret i32 %v
}
define void @set1586(i32 %v) {
  store i32 %v, ptr @g1586, align 4
  ret void
}
define i32 @get1586() {
  %v = load i32, ptr @g1586, align 4
  ret i32 %v
}
define void @set1587(i32 %v) {
  store i32 %v, ptr @g1587, align 4
  ret void
}
define i32 @get1587() {
  %v = load i32, ptr @g1587, align 4
  ret i32 %v
}
define void @set1588(i32 %v) {
  store i32 %v, ptr @g1588, align 4
  ret void
}
define i32 @get1588() {
  %v = load i32, ptr @g1588, align 4
  ret i32 %v
}
define void @set1589(i32 %v) {
  store i32 %v, ptr @g1589, align 4
  ret void
}
define i32 @get1589() {
  %v = load i32, ptr @g1589, align 4
  ret i32 %v
}
define void @set1590(i32 %v) {
  store i32 %v, ptr @g1590, align 4
  ret void
}
define i32 @get1590() {
  %v = load i32, ptr @g1590, align 4
  ret i32 %v
}
define void @set1591(i32 %v) {
  store i32 %v, ptr @g1591, align 4
  ret void
}
define i32 @get1591() {
  %v = load i32, ptr @g1591, align 4
  ret i32 %v
}
define void @set1592(i32 %v) {
  store i32 %v, ptr @g1592, align 4
  ret void
}
define i32 @get1592() {
  %v = load i32, ptr @g1592, align 4
  ret i32 %v
}
define void @set1593(i32 %v) {
  store i32 %v, ptr @g1593, align 4
  ret void
}
define i32 @get1593() {
  %v = load i32, ptr @g1593, align 4
  ret i32 %v
}
define void @set1594(i32 %v) {
  store i32 %v, ptr @g1594, align 4
  ret void
}
define i32 @get1594() {
  %v = load i32, ptr @g1594, align 4
  ret i32 %v
}
define void @set1595(i32 %v) {
  store i32 %v, ptr @g1595, align 4
  ret void
}
define i32 @get1595() {
  %v = load i32, ptr @g1595, align 4
  ret i32 %v
}
define void @set1596(i32 %v) {
  store i32 %v, ptr @g1596, align 4
  ret void
}
define i32 @get1596() {
  %v = load i32, ptr @g1596, align 4
  ret i32 %v
}
define void @set1597(i32 %v) {
  store i32 %v, ptr @g1597, align 4
  ret void
}
define i32 @get1597() {
  %v = load i32, ptr @g1597, align 4
  ret i32 %v
}
define void @set1598(i32 %v) {
  store i32 %v, ptr @g1598, align 4
  ret void
}
define i32 @get1598() {
  %v = load i32, ptr @g1598, align 4
  ret i32 %v
}
define void @set1599(i32 %v) {
  store i32 %v, ptr @g1599, align 4
  ret void
}
define i32 @get1599() {
  %v = load i32, ptr @g1599, align 4
  ret i32 %v
}
define void @set1600(i32 %v) {
  store i32 %v, ptr @g1600, align 4
  ret void
}
define i32 @get1600() {
  %v = load i32, ptr @g1600, align 4
  ret i32 %v
}
define void @set1601(i32 %v) {
  store i32 %v, ptr @g1601, align 4
  ret void
}
define i32 @get1601() {
  %v = load i32, ptr @g1601, align 4
  ret i32 %v
}
define void @set1602(i32 %v) {
  store i32 %v, ptr @g1602, align 4
  ret void
}
define i32 @get1602() {
  %v = load i32, ptr @g1602, align 4
  ret i32 %v
}
define void @set1603(i32 %v) {
  store i32 %v, ptr @g1603, align 4
  ret void
}
define i32 @get1603() {
  %v = load i32, ptr @g1603, align 4
  ret i32 %v
}
define void @set1604(i32 %v) {
  store i32 %v, ptr @g1604, align 4
  ret void
}
define i32 @get1604() {
  %v = load i32, ptr @g1604, align 4
  ret i32 %v
}
define void @set1605(i32 %v) {
  store i32 %v, ptr @g1605, align 4
  ret void
}
define i32 @get1605() {
  %v = load i32, ptr @g1605, align 4
  ret i32 %v
}
define void @set1606(i32 %v) {
  store i32 %v, ptr @g1606, align 4
  ret void
}
define i32 @get1606() {
  %v = load i32, ptr @g1606, align 4
  ret i32 %v
}
define void @set1607(i32 %v) {
  store i32 %v, ptr @g1607, align 4
  ret void
}
define i32 @get1607() {
  %v = load i32, ptr @g1607, align 4
  ret i32 %v
}
define void @set1608(i32 %v) {
  store i32 %v, ptr @g1608, align 4
  ret void
}
define i32 @get1608() {
  %v = load i32, ptr @g1608, align 4
  ret i32 %v
}
define void @set1609(i32 %v) {
  store i32 %v, ptr @g1609, align 4
  ret void
}
define i32 @get1609() {
  %v = load i32, ptr @g1609, align 4
  ret i32 %v
}
define void @set1610(i32 %v) {
  store i32 %v, ptr @g1610, align 4
  ret void
}
define i32 @get1610() {
  %v = load i32, ptr @g1610, align 4
  ret i32 %v
}
define void @set1611(i32 %v) {
  store i32 %v, ptr @g1611, align 4
  ret void
}
define i32 @get1611() {
  %v = load i32, ptr @g1611, align 4
  ret i32 %v
}
define void @set1612(i32 %v) {
  store i32 %v, ptr @g1612, align 4
  ret void
}
define i32 @get1612() {
  %v = load i32, ptr @g1612, align 4
  ret i32 %v
}
define void @set1613(i32 %v) {
  store i32 %v, ptr @g1613, align 4
  ret void
}
define i32 @get1613() {
  %v = load i32, ptr @g1613, align 4
  ret i32 %v
}
define void @set1614(i32 %v) {
  store i32 %v, ptr @g1614, align 4
  ret void
}
define i32 @get1614() {
  %v = load i32, ptr @g1614, align 4
  ret i32 %v
}
define void @set1615(i32 %v) {
  store i32 %v, ptr @g1615, align 4
  ret void
}
define i32 @get1615() {
  %v = load i32, ptr @g1615, align 4
  ret i32 %v
}
define void @set1616(i32 %v) {
  store i32 %v, ptr @g1616, align 4
  ret void
}
define i32 @get1616() {
  %v = load i32, ptr @g1616, align 4
  ret i32 %v
}
define void @set1617(i32 %v) {
  store i32 %v, ptr @g1617, align 4
  ret void
}
define i32 @get1617() {
  %v = load i32, ptr @g1617, align 4
  ret i32 %v
}
define void @set1618(i32 %v) {
  store i32 %v, ptr @g1618, align 4
  ret void
}
define i32 @get1618() {
  %v = load i32, ptr @g1618, align 4
  ret i32 %v
}
define void @set1619(i32 %v) {
  store i32 %v, ptr @g1619, align 4
  ret void
}
define i32 @get1619() {
  %v = load i32, ptr @g1619, align 4
  ret i32 %v
}
define void @set1620(i32 %v) {
  store i32 %v, ptr @g1620, align 4
  ret void
}
define i32 @get1620() {
  %v = load i32, ptr @g1620, align 4
  ret i32 %v
}
define void @set1621(i32 %v) {
  store i32 %v, ptr @g1621, align 4
  ret void
}
define i32 @get1621() {
  %v = load i32, ptr @g1621, align 4
  ret i32 %v
}
define void @set1622(i32 %v) {
  store i32 %v, ptr @g1622, align 4
  ret void
}
define i32 @get1622() {
  %v = load i32, ptr @g1622, align 4
  ret i32 %v
}
define void @set1623(i32 %v) {
  store i32 %v, ptr @g1623, align 4
  ret void
}
define i32 @get1623() {
  %v = load i32, ptr @g1623, align 4
  ret i32 %v
}
define void @set1624(i32 %v) {
  store i32 %v, ptr @g1624, align 4
  ret void
}
define i32 @get1624() {
  %v = load i32, ptr @g1624, align 4
  ret i32 %v
}
define void @set1625(i32 %v) {
  store i32 %v, ptr @g1625, align 4
  ret void
}
define i32 @get1625() {
  %v = load i32, ptr @g1625, align 4
  ret i32 %v
}
define void @set1626(i32 %v) {
  store i32 %v, ptr @g1626, align 4
  ret void
}
define i32 @get1626() {
  %v = load i32, ptr @g1626, align 4
  ret i32 %v
}
define void @set1627(i32 %v) {
  store i32 %v, ptr @g1627, align 4
  ret void
}
define i32 @get1627() {
  %v = load i32, ptr @g1627, align 4
  ret i32 %v
}
define void @set1628(i32 %v) {
  store i32 %v, ptr @g1628, align 4
  ret void
}
define i32 @get1628() {
  %v = load i32, ptr @g1628, align 4
  ret i32 %v
}
define void @set1629(i32 %v) {
  store i32 %v, ptr @g1629, align 4
  ret void
}
define i32 @get1629() {
  %v = load i32, ptr @g1629, align 4
  ret i32 %v
}
define void @set1630(i32 %v) {
  store i32 %v, ptr @g1630, align 4
  ret void
}
define i32 @get1630() {
  %v = load i32, ptr @g1630, align 4
  ret i32 %v
}
define void @set1631(i32 %v) {
  store i32 %v, ptr @g1631, align 4
  ret void
}
define i32 @get1631() {
  %v = load i32, ptr @g1631, align 4
  ret i32 %v
}
define void @set1632(i32 %v) {
  store i32 %v, ptr @g1632, align 4
  ret void
}
define i32 @get1632() {
  %v = load i32, ptr @g1632, align 4
  ret i32 %v
}
define void @set1633(i32 %v) {
  store i32 %v, ptr @g1633, align 4
  ret void
}
define i32 @get1633() {
  %v = load i32, ptr @g1633, align 4
  ret i32 %v
}
define void @set1634(i32 %v) {
  store i32 %v, ptr @g1634, align 4
  ret void
}
define i32 @get1634() {
  %v = load i32, ptr @g1634, align 4
  ret i32 %v
}
define void @set1635(i32 %v) {
  store i32 %v, ptr @g1635, align 4
  ret void
}
define i32 @get1635() {
  %v = load i32, ptr @g1635, align 4
  ret i32 %v
}
define void @set1636(i32 %v) {
  store i32 %v, ptr @g1636, align 4
  ret void
}
define i32 @get1636() {
  %v = load i32, ptr @g1636, align 4
  ret i32 %v
}
define void @set1637(i32 %v) {
  store i32 %v, ptr @g1637, align 4
  ret void
}
define i32 @get1637() {
  %v = load i32, ptr @g1637, align 4
  ret i32 %v
}
define void @set1638(i32 %v) {
  store i32 %v, ptr @g1638, align 4
  ret void
}
define i32 @get1638() {
  %v = load i32, ptr @g1638, align 4
  ret i32 %v
}
define void @set1639(i32 %v) {
  store i32 %v, ptr @g1639, align 4
  ret void
}
define i32 @get1639() {
  %v = load i32, ptr @g1639, align 4
  ret i32 %v
}
define void @set1640(i32 %v) {
  store i32 %v, ptr @g1640, align 4
  ret void
}
define i32 @get1640() {
  %v = load i32, ptr @g1640, align 4
  ret i32 %v
}
define void @set1641(i32 %v) {
  store i32 %v, ptr @g1641, align 4
  ret void
}
define i32 @get1641() {
  %v = load i32, ptr @g1641, align 4
  ret i32 %v
}
define void @set1642(i32 %v) {
  store i32 %v, ptr @g1642, align 4
  ret void
}
define i32 @get1642() {
  %v = load i32, ptr @g1642, align 4
  ret i32 %v
}
define void @set1643(i32 %v) {
  store i32 %v, ptr @g1643, align 4
  ret void
}
define i32 @get1643() {
  %v = load i32, ptr @g1643, align 4
  ret i32 %v
}
define void @set1644(i32 %v) {
  store i32 %v, ptr @g1644, align 4
  ret void
}
define i32 @get1644() {
  %v = load i32, ptr @g1644, align 4
  ret i32 %v
}
define void @set1645(i32 %v) {
  store i32 %v, ptr @g1645, align 4
  ret void
}
define i32 @get1645() {
  %v = load i32, ptr @g1645, align 4
  ret i32 %v
}
define void @set1646(i32 %v) {
  store i32 %v, ptr @g1646, align 4
  ret void
}
define i32 @get1646() {
  %v = load i32, ptr @g1646, align 4
  ret i32 %v
}
define void @set1647(i32 %v) {
  store i32 %v, ptr @g1647, align 4
  ret void
}
define i32 @get1647() {
  %v = load i32, ptr @g1647, align 4
  ret i32 %v
}
define void @set1648(i32 %v) {
  store i32 %v, ptr @g1648, align 4
  ret void
}
define i32 @get1648() {
  %v = load i32, ptr @g1648, align 4
  ret i32 %v
}
define void @set1649(i32 %v) {
  store i32 %v, ptr @g1649, align 4
  ret void
}
define i32 @get1649() {
  %v = load i32, ptr @g1649, align 4
  ret i32 %v
}
define void @set1650(i32 %v) {
  store i32 %v, ptr @g1650, align 4
  ret void
}
define i32 @get1650() {
  %v = load i32, ptr @g1650, align 4
  ret i32 %v
}
define void @set1651(i32 %v) {
  store i32 %v, ptr @g1651, align 4
  ret void
}
define i32 @get1651() {
  %v = load i32, ptr @g1651, align 4
  ret i32 %v
}
define void @set1652(i32 %v) {
  store i32 %v, ptr @g1652, align 4
  ret void
}
define i32 @get1652() {
  %v = load i32, ptr @g1652, align 4
  ret i32 %v
}
define void @set1653(i32 %v) {
  store i32 %v, ptr @g1653, align 4
  ret void
}
define i32 @get1653() {
  %v = load i32, ptr @g1653, align 4
  ret i32 %v
}
define void @set1654(i32 %v) {
  store i32 %v, ptr @g1654, align 4
  ret void
}
define i32 @get1654() {
  %v = load i32, ptr @g1654, align 4
  ret i32 %v
}
define void @set1655(i32 %v) {
  store i32 %v, ptr @g1655, align 4
  ret void
}
define i32 @get1655() {
  %v = load i32, ptr @g1655, align 4
  ret i32 %v
}
define void @set1656(i32 %v) {
  store i32 %v, ptr @g1656, align 4
  ret void
}
define i32 @get1656() {
  %v = load i32, ptr @g1656, align 4
  ret i32 %v
}
define void @set1657(i32 %v) {
  store i32 %v, ptr @g1657, align 4
  ret void
}
define i32 @get1657() {
  %v = load i32, ptr @g1657, align 4
  ret i32 %v
}
define void @set1658(i32 %v) {
  store i32 %v, ptr @g1658, align 4
  ret void
}
define i32 @get1658() {
  %v = load i32, ptr @g1658, align 4
  ret i32 %v
}
define void @set1659(i32 %v) {
  store i32 %v, ptr @g1659, align 4
  ret void
}
define i32 @get1659() {
  %v = load i32, ptr @g1659, align 4
  ret i32 %v
}
define void @set1660(i32 %v) {
  store i32 %v, ptr @g1660, align 4
  ret void
}
define i32 @get1660() {
  %v = load i32, ptr @g1660, align 4
  ret i32 %v
}
define void @set1661(i32 %v) {
  store i32 %v, ptr @g1661, align 4
  ret void
}
define i32 @get1661() {
  %v = load i32, ptr @g1661, align 4
  ret i32 %v
}
define void @set1662(i32 %v) {
  store i32 %v, ptr @g1662, align 4
  ret void
}
define i32 @get1662() {
  %v = load i32, ptr @g1662, align 4
  ret i32 %v
}
define void @set1663(i32 %v) {
  store i32 %v, ptr @g1663, align 4
  ret void
}
define i32 @get1663() {
  %v = load i32, ptr @g1663, align 4
  ret i32 %v
}
define void @set1664(i32 %v) {
  store i32 %v, ptr @g1664, align 4
  ret void
}
define i32 @get1664() {
  %v = load i32, ptr @g1664, align 4
  ret i32 %v
}
define void @set1665(i32 %v) {
  store i32 %v, ptr @g1665, align 4
  ret void
}
define i32 @get1665() {
  %v = load i32, ptr @g1665, align 4
  ret i32 %v
}
define void @set1666(i32 %v) {
  store i32 %v, ptr @g1666, align 4
  ret void
}
define i32 @get1666() {
  %v = load i32, ptr @g1666, align 4
  ret i32 %v
}
define void @set1667(i32 %v) {
  store i32 %v, ptr @g1667, align 4
  ret void
}
define i32 @get1667() {
  %v = load i32, ptr @g1667, align 4
  ret i32 %v
}
define void @set1668(i32 %v) {
  store i32 %v, ptr @g1668, align 4
  ret void
}
define i32 @get1668() {
  %v = load i32, ptr @g1668, align 4
  ret i32 %v
}
define void @set1669(i32 %v) {
  store i32 %v, ptr @g1669, align 4
  ret void
}
define i32 @get1669() {
  %v = load i32, ptr @g1669, align 4
  ret i32 %v
}
define void @set1670(i32 %v) {
  store i32 %v, ptr @g1670, align 4
  ret void
}
define i32 @get1670() {
  %v = load i32, ptr @g1670, align 4
  ret i32 %v
}
define void @set1671(i32 %v) {
  store i32 %v, ptr @g1671, align 4
  ret void
}
define i32 @get1671() {
  %v = load i32, ptr @g1671, align 4
  ret i32 %v
}
define void @set1672(i32 %v) {
  store i32 %v, ptr @g1672, align 4
  ret void
}
define i32 @get1672() {
  %v = load i32, ptr @g1672, align 4
  ret i32 %v
}
define void @set1673(i32 %v) {
  store i32 %v, ptr @g1673, align 4
  ret void
}
define i32 @get1673() {
  %v = load i32, ptr @g1673, align 4
  ret i32 %v
}
define void @set1674(i32 %v) {
  store i32 %v, ptr @g1674, align 4
  ret void
}
define i32 @get1674() {
  %v = load i32, ptr @g1674, align 4
  ret i32 %v
}
define void @set1675(i32 %v) {
  store i32 %v, ptr @g1675, align 4
  ret void
}
define i32 @get1675() {
  %v = load i32, ptr @g1675, align 4
  ret i32 %v
}
define void @set1676(i32 %v) {
  store i32 %v, ptr @g1676, align 4
  ret void
}
define i32 @get1676() {
  %v = load i32, ptr @g1676, align 4
  ret i32 %v
}
define void @set1677(i32 %v) {
  store i32 %v, ptr @g1677, align 4
  ret void
}
define i32 @get1677() {
  %v = load i32, ptr @g1677, align 4
  ret i32 %v
}
define void @set1678(i32 %v) {
  store i32 %v, ptr @g1678, align 4
  ret void
}
define i32 @get1678() {
  %v = load i32, ptr @g1678, align 4
  ret i32 %v
}
define void @set1679(i32 %v) {
  store i32 %v, ptr @g1679, align 4
  ret void
}
define i32 @get1679() {
  %v = load i32, ptr @g1679, align 4
  ret i32 %v
}
define void @set1680(i32 %v) {
  store i32 %v, ptr @g1680, align 4
  ret void
}
define i32 @get1680() {
  %v = load i32, ptr @g1680, align 4
  ret i32 %v
}
define void @set1681(i32 %v) {
  store i32 %v, ptr @g1681, align 4
  ret void
}
define i32 @get1681() {
  %v = load i32, ptr @g1681, align 4
  ret i32 %v
}
define void @set1682(i32 %v) {
  store i32 %v, ptr @g1682, align 4
  ret void
}
define i32 @get1682() {
  %v = load i32, ptr @g1682, align 4
  ret i32 %v
}
define void @set1683(i32 %v) {
  store i32 %v, ptr @g1683, align 4
  ret void
}
define i32 @get1683() {
  %v = load i32, ptr @g1683, align 4
  ret i32 %v
}
define void @set1684(i32 %v) {
  store i32 %v, ptr @g1684, align 4
  ret void
}
define i32 @get1684() {
  %v = load i32, ptr @g1684, align 4
  ret i32 %v
}
define void @set1685(i32 %v) {
  store i32 %v, ptr @g1685, align 4
  ret void
}
define i32 @get1685() {
  %v = load i32, ptr @g1685, align 4
  ret i32 %v
}
define void @set1686(i32 %v) {
  store i32 %v, ptr @g1686, align 4
  ret void
}
define i32 @get1686() {
  %v = load i32, ptr @g1686, align 4
  ret i32 %v
}
define void @set1687(i32 %v) {
  store i32 %v, ptr @g1687, align 4
  ret void
}
define i32 @get1687() {
  %v = load i32, ptr @g1687, align 4
  ret i32 %v
}
define void @set1688(i32 %v) {
  store i32 %v, ptr @g1688, align 4
  ret void
}
define i32 @get1688() {
  %v = load i32, ptr @g1688, align 4
  ret i32 %v
}
define void @set1689(i32 %v) {
  store i32 %v, ptr @g1689, align 4
  ret void
}
define i32 @get1689() {
  %v = load i32, ptr @g1689, align 4
  ret i32 %v
}
define void @set1690(i32 %v) {
  store i32 %v, ptr @g1690, align 4
  ret void
}
define i32 @get1690() {
  %v = load i32, ptr @g1690, align 4
  ret i32 %v
}
define void @set1691(i32 %v) {
  store i32 %v, ptr @g1691, align 4
  ret void
}
define i32 @get1691() {
  %v = load i32, ptr @g1691, align 4
  ret i32 %v
}
define void @set1692(i32 %v) {
  store i32 %v, ptr @g1692, align 4
  ret void
}
define i32 @get1692() {
  %v = load i32, ptr @g1692, align 4
  ret i32 %v
}
define void @set1693(i32 %v) {
  store i32 %v, ptr @g1693, align 4
  ret void
}
define i32 @get1693() {
  %v = load i32, ptr @g1693, align 4
  ret i32 %v
}
define void @set1694(i32 %v) {
  store i32 %v, ptr @g1694, align 4
  ret void
}
define i32 @get1694() {
  %v = load i32, ptr @g1694, align 4
  ret i32 %v
}
define void @set1695(i32 %v) {
  store i32 %v, ptr @g1695, align 4
  ret void
}
define i32 @get1695() {
  %v = load i32, ptr @g1695, align 4
  ret i32 %v
}
define void @set1696(i32 %v) {
  store i32 %v, ptr @g1696, align 4
  ret void
}
define i32 @get1696() {
  %v = load i32, ptr @g1696, align 4
  ret i32 %v
}
define void @set1697(i32 %v) {
  store i32 %v, ptr @g1697, align 4
  ret void
}
define i32 @get1697() {
  %v = load i32, ptr @g1697, align 4
  ret i32 %v
}
define void @set1698(i32 %v) {
  store i32 %v, ptr @g1698, align 4
  ret void
}
define i32 @get1698() {
  %v = load i32, ptr @g1698, align 4
  ret i32 %v
}
define void @set1699(i32 %v) {
  store i32 %v, ptr @g1699, align 4
  ret void
}
define i32 @get1699() {
  %v = load i32, ptr @g1699, align 4
  ret i32 %v
}
define void @set1700(i32 %v) {
  store i32 %v, ptr @g1700, align 4
  ret void
}
define i32 @get1700() {
  %v = load i32, ptr @g1700, align 4
  ret i32 %v
}
define void @set1701(i32 %v) {
  store i32 %v, ptr @g1701, align 4
  ret void
}
define i32 @get1701() {
  %v = load i32, ptr @g1701, align 4
  ret i32 %v
}
define void @set1702(i32 %v) {
  store i32 %v, ptr @g1702, align 4
  ret void
}
define i32 @get1702() {
  %v = load i32, ptr @g1702, align 4
  ret i32 %v
}
define void @set1703(i32 %v) {
  store i32 %v, ptr @g1703, align 4
  ret void
}
define i32 @get1703() {
  %v = load i32, ptr @g1703, align 4
  ret i32 %v
}
define void @set1704(i32 %v) {
  store i32 %v, ptr @g1704, align 4
  ret void
}
define i32 @get1704() {
  %v = load i32, ptr @g1704, align 4
  ret i32 %v
}
define void @set1705(i32 %v) {
  store i32 %v, ptr @g1705, align 4
  ret void
}
define i32 @get1705() {
  %v = load i32, ptr @g1705, align 4
  ret i32 %v
}
define void @set1706(i32 %v) {
  store i32 %v, ptr @g1706, align 4
  ret void
}
define i32 @get1706() {
  %v = load i32, ptr @g1706, align 4
  ret i32 %v
}
define void @set1707(i32 %v) {
  store i32 %v, ptr @g1707, align 4
  ret void
}
define i32 @get1707() {
  %v = load i32, ptr @g1707, align 4
  ret i32 %v
}
define void @set1708(i32 %v) {
  store i32 %v, ptr @g1708, align 4
  ret void
}
define i32 @get1708() {
  %v = load i32, ptr @g1708, align 4
  ret i32 %v
}
define void @set1709(i32 %v) {
  store i32 %v, ptr @g1709, align 4
  ret void
}
define i32 @get1709() {
  %v = load i32, ptr @g1709, align 4
  ret i32 %v
}
define void @set1710(i32 %v) {
  store i32 %v, ptr @g1710, align 4
  ret void
}
define i32 @get1710() {
  %v = load i32, ptr @g1710, align 4
  ret i32 %v
}
define void @set1711(i32 %v) {
  store i32 %v, ptr @g1711, align 4
  ret void
}
define i32 @get1711() {
  %v = load i32, ptr @g1711, align 4
  ret i32 %v
}
define void @set1712(i32 %v) {
  store i32 %v, ptr @g1712, align 4
  ret void
}
define i32 @get1712() {
  %v = load i32, ptr @g1712, align 4
  ret i32 %v
}
define void @set1713(i32 %v) {
  store i32 %v, ptr @g1713, align 4
  ret void
}
define i32 @get1713() {
  %v = load i32, ptr @g1713, align 4
  ret i32 %v
}
define void @set1714(i32 %v) {
  store i32 %v, ptr @g1714, align 4
  ret void
}
define i32 @get1714() {
  %v = load i32, ptr @g1714, align 4
  ret i32 %v
}
define void @set1715(i32 %v) {
  store i32 %v, ptr @g1715, align 4
  ret void
}
define i32 @get1715() {
  %v = load i32, ptr @g1715, align 4
  ret i32 %v
}
define void @set1716(i32 %v) {
  store i32 %v, ptr @g1716, align 4
  ret void
}
define i32 @get1716() {
  %v = load i32, ptr @g1716, align 4
  ret i32 %v
}
define void @set1717(i32 %v) {
  store i32 %v, ptr @g1717, align 4
  ret void
}
define i32 @get1717() {
  %v = load i32, ptr @g1717, align 4
  ret i32 %v
}
define void @set1718(i32 %v) {
  store i32 %v, ptr @g1718, align 4
  ret void
}
define i32 @get1718() {
  %v = load i32, ptr @g1718, align 4
  ret i32 %v
}
define void @set1719(i32 %v) {
  store i32 %v, ptr @g1719, align 4
  ret void
}
define i32 @get1719() {
  %v = load i32, ptr @g1719, align 4
  ret i32 %v
}
define void @set1720(i32 %v) {
  store i32 %v, ptr @g1720, align 4
  ret void
}
define i32 @get1720() {
  %v = load i32, ptr @g1720, align 4
  ret i32 %v
}
define void @set1721(i32 %v) {
  store i32 %v, ptr @g1721, align 4
  ret void
}
define i32 @get1721() {
  %v = load i32, ptr @g1721, align 4
  ret i32 %v
}
define void @set1722(i32 %v) {
  store i32 %v, ptr @g1722, align 4
  ret void
}
define i32 @get1722() {
  %v = load i32, ptr @g1722, align 4
  ret i32 %v
}
define void @set1723(i32 %v) {
  store i32 %v, ptr @g1723, align 4
  ret void
}
define i32 @get1723() {
  %v = load i32, ptr @g1723, align 4
  ret i32 %v
}
define void @set1724(i32 %v) {
  store i32 %v, ptr @g1724, align 4
  ret void
}
define i32 @get1724() {
  %v = load i32, ptr @g1724, align 4
  ret i32 %v
}
define void @set1725(i32 %v) {
  store i32 %v, ptr @g1725, align 4
  ret void
}
define i32 @get1725() {
  %v = load i32, ptr @g1725, align 4
  ret i32 %v
}
define void @set1726(i32 %v) {
  store i32 %v, ptr @g1726, align 4
  ret void
}
define i32 @get1726() {
  %v = load i32, ptr @g1726, align 4
  ret i32 %v
}
define void @set1727(i32 %v) {
  store i32 %v, ptr @g1727, align 4
  ret void
}
define i32 @get1727() {
  %v = load i32, ptr @g1727, align 4
  ret i32 %v
}
define void @set1728(i32 %v) {
  store i32 %v, ptr @g1728, align 4
  ret void
}
define i32 @get1728() {
  %v = load i32, ptr @g1728, align 4
  ret i32 %v
}
define void @set1729(i32 %v) {
  store i32 %v, ptr @g1729, align 4
  ret void
}
define i32 @get1729() {
  %v = load i32, ptr @g1729, align 4
  ret i32 %v
}
define void @set1730(i32 %v) {
  store i32 %v, ptr @g1730, align 4
  ret void
}
define i32 @get1730() {
  %v = load i32, ptr @g1730, align 4
  ret i32 %v
}
define void @set1731(i32 %v) {
  store i32 %v, ptr @g1731, align 4
  ret void
}
define i32 @get1731() {
  %v = load i32, ptr @g1731, align 4
  ret i32 %v
}
define void @set1732(i32 %v) {
  store i32 %v, ptr @g1732, align 4
  ret void
}
define i32 @get1732() {
  %v = load i32, ptr @g1732, align 4
  ret i32 %v
}
define void @set1733(i32 %v) {
  store i32 %v, ptr @g1733, align 4
  ret void
}
define i32 @get1733() {
  %v = load i32, ptr @g1733, align 4
  ret i32 %v
}
define void @set1734(i32 %v) {
  store i32 %v, ptr @g1734, align 4
  ret void
}
define i32 @get1734() {
  %v = load i32, ptr @g1734, align 4
  ret i32 %v
}
define void @set1735(i32 %v) {
  store i32 %v, ptr @g1735, align 4
  ret void
}
define i32 @get1735() {
  %v = load i32, ptr @g1735, align 4
  ret i32 %v
}
define void @set1736(i32 %v) {
  store i32 %v, ptr @g1736, align 4
  ret void
}
define i32 @get1736() {
  %v = load i32, ptr @g1736, align 4
  ret i32 %v
}
define void @set1737(i32 %v) {
  store i32 %v, ptr @g1737, align 4
  ret void
}
define i32 @get1737() {
  %v = load i32, ptr @g1737, align 4
  ret i32 %v
}
define void @set1738(i32 %v) {
  store i32 %v, ptr @g1738, align 4
  ret void
}
define i32 @get1738() {
  %v = load i32, ptr @g1738, align 4
  ret i32 %v
}
define void @set1739(i32 %v) {
  store i32 %v, ptr @g1739, align 4
  ret void
}
define i32 @get1739() {
  %v = load i32, ptr @g1739, align 4
  ret i32 %v
}
define void @set1740(i32 %v) {
  store i32 %v, ptr @g1740, align 4
  ret void
}
define i32 @get1740() {
  %v = load i32, ptr @g1740, align 4
  ret i32 %v
}
define void @set1741(i32 %v) {
  store i32 %v, ptr @g1741, align 4
  ret void
}
define i32 @get1741() {
  %v = load i32, ptr @g1741, align 4
  ret i32 %v
}
define void @set1742(i32 %v) {
  store i32 %v, ptr @g1742, align 4
  ret void
}
define i32 @get1742() {
  %v = load i32, ptr @g1742, align 4
  ret i32 %v
}
define void @set1743(i32 %v) {
  store i32 %v, ptr @g1743, align 4
  ret void
}
define i32 @get1743() {
  %v = load i32, ptr @g1743, align 4
  ret i32 %v
}
define void @set1744(i32 %v) {
  store i32 %v, ptr @g1744, align 4
  ret void
}
define i32 @get1744() {
  %v = load i32, ptr @g1744, align 4
  ret i32 %v
}
define void @set1745(i32 %v) {
  store i32 %v, ptr @g1745, align 4
  ret void
}
define i32 @get1745() {
  %v = load i32, ptr @g1745, align 4
  ret i32 %v
}
define void @set1746(i32 %v) {
  store i32 %v, ptr @g1746, align 4
  ret void
}
define i32 @get1746() {
  %v = load i32, ptr @g1746, align 4
  ret i32 %v
}
define void @set1747(i32 %v) {
  store i32 %v, ptr @g1747, align 4
  ret void
}
define i32 @get1747() {
  %v = load i32, ptr @g1747, align 4
  ret i32 %v
}
define void @set1748(i32 %v) {
  store i32 %v, ptr @g1748, align 4
  ret void
}
define i32 @get1748() {
  %v = load i32, ptr @g1748, align 4
  ret i32 %v
}
define void @set1749(i32 %v) {
  store i32 %v, ptr @g1749, align 4
  ret void
}
define i32 @get1749() {
  %v = load i32, ptr @g1749, align 4
  ret i32 %v
}
define void @set1750(i32 %v) {
  store i32 %v, ptr @g1750, align 4
  ret void
}
define i32 @get1750() {
  %v = load i32, ptr @g1750, align 4
  ret i32 %v
}
define void @set1751(i32 %v) {
  store i32 %v, ptr @g1751, align 4
  ret void
}
define i32 @get1751() {
  %v = load i32, ptr @g1751, align 4
  ret i32 %v
}
define void @set1752(i32 %v) {
  store i32 %v, ptr @g1752, align 4
  ret void
}
define i32 @get1752() {
  %v = load i32, ptr @g1752, align 4
  ret i32 %v
}
define void @set1753(i32 %v) {
  store i32 %v, ptr @g1753, align 4
  ret void
}
define i32 @get1753() {
  %v = load i32, ptr @g1753, align 4
  ret i32 %v
}
define void @set1754(i32 %v) {
  store i32 %v, ptr @g1754, align 4
  ret void
}
define i32 @get1754() {
  %v = load i32, ptr @g1754, align 4
  ret i32 %v
}
define void @set1755(i32 %v) {
  store i32 %v, ptr @g1755, align 4
  ret void
}
define i32 @get1755() {
  %v = load i32, ptr @g1755, align 4
  ret i32 %v
}
define void @set1756(i32 %v) {
  store i32 %v, ptr @g1756, align 4
  ret void
}
define i32 @get1756() {
  %v = load i32, ptr @g1756, align 4
  ret i32 %v
}
define void @set1757(i32 %v) {
  store i32 %v, ptr @g1757, align 4
  ret void
}
define i32 @get1757() {
  %v = load i32, ptr @g1757, align 4
  ret i32 %v
}
define void @set1758(i32 %v) {
  store i32 %v, ptr @g1758, align 4
  ret void
}
define i32 @get1758() {
  %v = load i32, ptr @g1758, align 4
  ret i32 %v
}
define void @set1759(i32 %v) {
  store i32 %v, ptr @g1759, align 4
  ret void
}
define i32 @get1759() {
  %v = load i32, ptr @g1759, align 4
  ret i32 %v
}
define void @set1760(i32 %v) {
  store i32 %v, ptr @g1760, align 4
  ret void
}
define i32 @get1760() {
  %v = load i32, ptr @g1760, align 4
  ret i32 %v
}
define void @set1761(i32 %v) {
  store i32 %v, ptr @g1761, align 4
  ret void
}
define i32 @get1761() {
  %v = load i32, ptr @g1761, align 4
  ret i32 %v
}
define void @set1762(i32 %v) {
  store i32 %v, ptr @g1762, align 4
  ret void
}
define i32 @get1762() {
  %v = load i32, ptr @g1762, align 4
  ret i32 %v
}
define void @set1763(i32 %v) {
  store i32 %v, ptr @g1763, align 4
  ret void
}
define i32 @get1763() {
  %v = load i32, ptr @g1763, align 4
  ret i32 %v
}
define void @set1764(i32 %v) {
  store i32 %v, ptr @g1764, align 4
  ret void
}
define i32 @get1764() {
  %v = load i32, ptr @g1764, align 4
  ret i32 %v
}
define void @set1765(i32 %v) {
  store i32 %v, ptr @g1765, align 4
  ret void
}
define i32 @get1765() {
  %v = load i32, ptr @g1765, align 4
  ret i32 %v
}
define void @set1766(i32 %v) {
  store i32 %v, ptr @g1766, align 4
  ret void
}
define i32 @get1766() {
  %v = load i32, ptr @g1766, align 4
  ret i32 %v
}
define void @set1767(i32 %v) {
  store i32 %v, ptr @g1767, align 4
  ret void
}
define i32 @get1767() {
  %v = load i32, ptr @g1767, align 4
  ret i32 %v
}
define void @set1768(i32 %v) {
  store i32 %v, ptr @g1768, align 4
  ret void
}
define i32 @get1768() {
  %v = load i32, ptr @g1768, align 4
  ret i32 %v
}
define void @set1769(i32 %v) {
  store i32 %v, ptr @g1769, align 4
  ret void
}
define i32 @get1769() {
  %v = load i32, ptr @g1769, align 4
  ret i32 %v
}
define void @set1770(i32 %v) {
  store i32 %v, ptr @g1770, align 4
  ret void
}
define i32 @get1770() {
  %v = load i32, ptr @g1770, align 4
  ret i32 %v
}
define void @set1771(i32 %v) {
  store i32 %v, ptr @g1771, align 4
  ret void
}
define i32 @get1771() {
  %v = load i32, ptr @g1771, align 4
  ret i32 %v
}
define void @set1772(i32 %v) {
  store i32 %v, ptr @g1772, align 4
  ret void
}
define i32 @get1772() {
  %v = load i32, ptr @g1772, align 4
  ret i32 %v
}
define void @set1773(i32 %v) {
  store i32 %v, ptr @g1773, align 4
  ret void
}
define i32 @get1773() {
  %v = load i32, ptr @g1773, align 4
  ret i32 %v
}
define void @set1774(i32 %v) {
  store i32 %v, ptr @g1774, align 4
  ret void
}
define i32 @get1774() {
  %v = load i32, ptr @g1774, align 4
  ret i32 %v
}
define void @set1775(i32 %v) {
  store i32 %v, ptr @g1775, align 4
  ret void
}
define i32 @get1775() {
  %v = load i32, ptr @g1775, align 4
  ret i32 %v
}
define void @set1776(i32 %v) {
  store i32 %v, ptr @g1776, align 4
  ret void
}
define i32 @get1776() {
  %v = load i32, ptr @g1776, align 4
  ret i32 %v
}
define void @set1777(i32 %v) {
  store i32 %v, ptr @g1777, align 4
  ret void
}
define i32 @get1777() {
  %v = load i32, ptr @g1777, align 4
  ret i32 %v
}
define void @set1778(i32 %v) {
  store i32 %v, ptr @g1778, align 4
  ret void
}
define i32 @get1778() {
  %v = load i32, ptr @g1778, align 4
  ret i32 %v
}
define void @set1779(i32 %v) {
  store i32 %v, ptr @g1779, align 4
  ret void
}
define i32 @get1779() {
  %v = load i32, ptr @g1779, align 4
  ret i32 %v
}
define void @set1780(i32 %v) {
  store i32 %v, ptr @g1780, align 4
  ret void
}
define i32 @get1780() {
  %v = load i32, ptr @g1780, align 4
  ret i32 %v
}
define void @set1781(i32 %v) {
  store i32 %v, ptr @g1781, align 4
  ret void
}
define i32 @get1781() {
  %v = load i32, ptr @g1781, align 4
  ret i32 %v
}
define void @set1782(i32 %v) {
  store i32 %v, ptr @g1782, align 4
  ret void
}
define i32 @get1782() {
  %v = load i32, ptr @g1782, align 4
  ret i32 %v
}
define void @set1783(i32 %v) {
  store i32 %v, ptr @g1783, align 4
  ret void
}
define i32 @get1783() {
  %v = load i32, ptr @g1783, align 4
  ret i32 %v
}
define void @set1784(i32 %v) {
  store i32 %v, ptr @g1784, align 4
  ret void
}
define i32 @get1784() {
  %v = load i32, ptr @g1784, align 4
  ret i32 %v
}
define void @set1785(i32 %v) {
  store i32 %v, ptr @g1785, align 4
  ret void
}
define i32 @get1785() {
  %v = load i32, ptr @g1785, align 4
  ret i32 %v
}
define void @set1786(i32 %v) {
  store i32 %v, ptr @g1786, align 4
  ret void
}
define i32 @get1786() {
  %v = load i32, ptr @g1786, align 4
  ret i32 %v
}
define void @set1787(i32 %v) {
  store i32 %v, ptr @g1787, align 4
  ret void
}
define i32 @get1787() {
  %v = load i32, ptr @g1787, align 4
  ret i32 %v
}
define void @set1788(i32 %v) {
  store i32 %v, ptr @g1788, align 4
  ret void
}
define i32 @get1788() {
  %v = load i32, ptr @g1788, align 4
  ret i32 %v
}
define void @set1789(i32 %v) {
  store i32 %v, ptr @g1789, align 4
  ret void
}
define i32 @get1789() {
  %v = load i32, ptr @g1789, align 4
  ret i32 %v
}
define void @set1790(i32 %v) {
  store i32 %v, ptr @g1790, align 4
  ret void
}
define i32 @get1790() {
  %v = load i32, ptr @g1790, align 4
  ret i32 %v
}
define void @set1791(i32 %v) {
  store i32 %v, ptr @g1791, align 4
  ret void
}
define i32 @get1791() {
  %v = load i32, ptr @g1791, align 4
  ret i32 %v
}
define void @set1792(i32 %v) {
  store i32 %v, ptr @g1792, align 4
  ret void
}
define i32 @get1792() {
  %v = load i32, ptr @g1792, align 4
  ret i32 %v
}
define void @set1793(i32 %v) {
  store i32 %v, ptr @g1793, align 4
  ret void
}
define i32 @get1793() {
  %v = load i32, ptr @g1793, align 4
  ret i32 %v
}
define void @set1794(i32 %v) {
  store i32 %v, ptr @g1794, align 4
  ret void
}
define i32 @get1794() {
  %v = load i32, ptr @g1794, align 4
  ret i32 %v
}
define void @set1795(i32 %v) {
  store i32 %v, ptr @g1795, align 4
  ret void
}
define i32 @get1795() {
  %v = load i32, ptr @g1795, align 4
  ret i32 %v
}
define void @set1796(i32 %v) {
  store i32 %v, ptr @g1796, align 4
  ret void
}
define i32 @get1796() {
  %v = load i32, ptr @g1796, align 4
  ret i32 %v
}
define void @set1797(i32 %v) {
  store i32 %v, ptr @g1797, align 4
  ret void
}
define i32 @get1797() {
  %v = load i32, ptr @g1797, align 4
  ret i32 %v
}
define void @set1798(i32 %v) {
  store i32 %v, ptr @g1798, align 4
  ret void
}
define i32 @get1798() {
  %v = load i32, ptr @g1798, align 4
  ret i32 %v
}
define void @set1799(i32 %v) {
  store i32 %v, ptr @g1799, align 4
  ret void
}
define i32 @get1799() {
  %v = load i32, ptr @g1799, align 4
  ret i32 %v
}
define void @set1800(i32 %v) {
  store i32 %v, ptr @g1800, align 4
  ret void
}
define i32 @get1800() {
  %v = load i32, ptr @g1800, align 4
  ret i32 %v
}
define void @set1801(i32 %v) {
  store i32 %v, ptr @g1801, align 4
  ret void
}
define i32 @get1801() {
  %v = load i32, ptr @g1801, align 4
  ret i32 %v
}
define void @set1802(i32 %v) {
  store i32 %v, ptr @g1802, align 4
  ret void
}
define i32 @get1802() {
  %v = load i32, ptr @g1802, align 4
  ret i32 %v
}
define void @set1803(i32 %v) {
  store i32 %v, ptr @g1803, align 4
  ret void
}
define i32 @get1803() {
  %v = load i32, ptr @g1803, align 4
  ret i32 %v
}
define void @set1804(i32 %v) {
  store i32 %v, ptr @g1804, align 4
  ret void
}
define i32 @get1804() {
  %v = load i32, ptr @g1804, align 4
  ret i32 %v
}
define void @set1805(i32 %v) {
  store i32 %v, ptr @g1805, align 4
  ret void
}
define i32 @get1805() {
  %v = load i32, ptr @g1805, align 4
  ret i32 %v
}
define void @set1806(i32 %v) {
  store i32 %v, ptr @g1806, align 4
  ret void
}
define i32 @get1806() {
  %v = load i32, ptr @g1806, align 4
  ret i32 %v
}
define void @set1807(i32 %v) {
  store i32 %v, ptr @g1807, align 4
  ret void
}
define i32 @get1807() {
  %v = load i32, ptr @g1807, align 4
  ret i32 %v
}
define void @set1808(i32 %v) {
  store i32 %v, ptr @g1808, align 4
  ret void
}
define i32 @get1808() {
  %v = load i32, ptr @g1808, align 4
  ret i32 %v
}
define void @set1809(i32 %v) {
  store i32 %v, ptr @g1809, align 4
  ret void
}
define i32 @get1809() {
  %v = load i32, ptr @g1809, align 4
  ret i32 %v
}
define void @set1810(i32 %v) {
  store i32 %v, ptr @g1810, align 4
  ret void
}
define i32 @get1810() {
  %v = load i32, ptr @g1810, align 4
  ret i32 %v
}
define void @set1811(i32 %v) {
  store i32 %v, ptr @g1811, align 4
  ret void
}
define i32 @get1811() {
  %v = load i32, ptr @g1811, align 4
  ret i32 %v
}
define void @set1812(i32 %v) {
  store i32 %v, ptr @g1812, align 4
  ret void
}
define i32 @get1812() {
  %v = load i32, ptr @g1812, align 4
  ret i32 %v
}
define void @set1813(i32 %v) {
  store i32 %v, ptr @g1813, align 4
  ret void
}
define i32 @get1813() {
  %v = load i32, ptr @g1813, align 4
  ret i32 %v
}
define void @set1814(i32 %v) {
  store i32 %v, ptr @g1814, align 4
  ret void
}
define i32 @get1814() {
  %v = load i32, ptr @g1814, align 4
  ret i32 %v
}
define void @set1815(i32 %v) {
  store i32 %v, ptr @g1815, align 4
  ret void
}
define i32 @get1815() {
  %v = load i32, ptr @g1815, align 4
  ret i32 %v
}
define void @set1816(i32 %v) {
  store i32 %v, ptr @g1816, align 4
  ret void
}
define i32 @get1816() {
  %v = load i32, ptr @g1816, align 4
  ret i32 %v
}
define void @set1817(i32 %v) {
  store i32 %v, ptr @g1817, align 4
  ret void
}
define i32 @get1817() {
  %v = load i32, ptr @g1817, align 4
  ret i32 %v
}
define void @set1818(i32 %v) {
  store i32 %v, ptr @g1818, align 4
  ret void
}
define i32 @get1818() {
  %v = load i32, ptr @g1818, align 4
  ret i32 %v
}
define void @set1819(i32 %v) {
  store i32 %v, ptr @g1819, align 4
  ret void
}
define i32 @get1819() {
  %v = load i32, ptr @g1819, align 4
  ret i32 %v
}
define void @set1820(i32 %v) {
  store i32 %v, ptr @g1820, align 4
  ret void
}
define i32 @get1820() {
  %v = load i32, ptr @g1820, align 4
  ret i32 %v
}
define void @set1821(i32 %v) {
  store i32 %v, ptr @g1821, align 4
  ret void
}
define i32 @get1821() {
  %v = load i32, ptr @g1821, align 4
  ret i32 %v
}
define void @set1822(i32 %v) {
  store i32 %v, ptr @g1822, align 4
  ret void
}
define i32 @get1822() {
  %v = load i32, ptr @g1822, align 4
  ret i32 %v
}
define void @set1823(i32 %v) {
  store i32 %v, ptr @g1823, align 4
  ret void
}
define i32 @get1823() {
  %v = load i32, ptr @g1823, align 4
  ret i32 %v
}
define void @set1824(i32 %v) {
  store i32 %v, ptr @g1824, align 4
  ret void
}
define i32 @get1824() {
  %v = load i32, ptr @g1824, align 4
  ret i32 %v
}
define void @set1825(i32 %v) {
  store i32 %v, ptr @g1825, align 4
  ret void
}
define i32 @get1825() {
  %v = load i32, ptr @g1825, align 4
  ret i32 %v
}
define void @set1826(i32 %v) {
  store i32 %v, ptr @g1826, align 4
  ret void
}
define i32 @get1826() {
  %v = load i32, ptr @g1826, align 4
  ret i32 %v
}
define void @set1827(i32 %v) {
  store i32 %v, ptr @g1827, align 4
  ret void
}
define i32 @get1827() {
  %v = load i32, ptr @g1827, align 4
  ret i32 %v
}
define void @set1828(i32 %v) {
  store i32 %v, ptr @g1828, align 4
  ret void
}
define i32 @get1828() {
  %v = load i32, ptr @g1828, align 4
  ret i32 %v
}
define void @set1829(i32 %v) {
  store i32 %v, ptr @g1829, align 4
  ret void
}
define i32 @get1829() {
  %v = load i32, ptr @g1829, align 4
  ret i32 %v
}
define void @set1830(i32 %v) {
  store i32 %v, ptr @g1830, align 4
  ret void
}
define i32 @get1830() {
  %v = load i32, ptr @g1830, align 4
  ret i32 %v
}
define void @set1831(i32 %v) {
  store i32 %v, ptr @g1831, align 4
  ret void
}
define i32 @get1831() {
  %v = load i32, ptr @g1831, align 4
  ret i32 %v
}
define void @set1832(i32 %v) {
  store i32 %v, ptr @g1832, align 4
  ret void
}
define i32 @get1832() {
  %v = load i32, ptr @g1832, align 4
  ret i32 %v
}
define void @set1833(i32 %v) {
  store i32 %v, ptr @g1833, align 4
  ret void
}
define i32 @get1833() {
  %v = load i32, ptr @g1833, align 4
  ret i32 %v
}
define void @set1834(i32 %v) {
  store i32 %v, ptr @g1834, align 4
  ret void
}
define i32 @get1834() {
  %v = load i32, ptr @g1834, align 4
  ret i32 %v
}
define void @set1835(i32 %v) {
  store i32 %v, ptr @g1835, align 4
  ret void
}
define i32 @get1835() {
  %v = load i32, ptr @g1835, align 4
  ret i32 %v
}
define void @set1836(i32 %v) {
  store i32 %v, ptr @g1836, align 4
  ret void
}
define i32 @get1836() {
  %v = load i32, ptr @g1836, align 4
  ret i32 %v
}
define void @set1837(i32 %v) {
  store i32 %v, ptr @g1837, align 4
  ret void
}
define i32 @get1837() {
  %v = load i32, ptr @g1837, align 4
  ret i32 %v
}
define void @set1838(i32 %v) {
  store i32 %v, ptr @g1838, align 4
  ret void
}
define i32 @get1838() {
  %v = load i32, ptr @g1838, align 4
  ret i32 %v
}
define void @set1839(i32 %v) {
  store i32 %v, ptr @g1839, align 4
  ret void
}
define i32 @get1839() {
  %v = load i32, ptr @g1839, align 4
  ret i32 %v
}
define void @set1840(i32 %v) {
  store i32 %v, ptr @g1840, align 4
  ret void
}
define i32 @get1840() {
  %v = load i32, ptr @g1840, align 4
  ret i32 %v
}
define void @set1841(i32 %v) {
  store i32 %v, ptr @g1841, align 4
  ret void
}
define i32 @get1841() {
  %v = load i32, ptr @g1841, align 4
  ret i32 %v
}
define void @set1842(i32 %v) {
  store i32 %v, ptr @g1842, align 4
  ret void
}
define i32 @get1842() {
  %v = load i32, ptr @g1842, align 4
  ret i32 %v
}
define void @set1843(i32 %v) {
  store i32 %v, ptr @g1843, align 4
  ret void
}
define i32 @get1843() {
  %v = load i32, ptr @g1843, align 4
  ret i32 %v
}
define void @set1844(i32 %v) {
  store i32 %v, ptr @g1844, align 4
  ret void
}
define i32 @get1844() {
  %v = load i32, ptr @g1844, align 4
  ret i32 %v
}
define void @set1845(i32 %v) {
  store i32 %v, ptr @g1845, align 4
  ret void
}
define i32 @get1845() {
  %v = load i32, ptr @g1845, align 4
  ret i32 %v
}
define void @set1846(i32 %v) {
  store i32 %v, ptr @g1846, align 4
  ret void
}
define i32 @get1846() {
  %v = load i32, ptr @g1846, align 4
  ret i32 %v
}
define void @set1847(i32 %v) {
  store i32 %v, ptr @g1847, align 4
  ret void
}
define i32 @get1847() {
  %v = load i32, ptr @g1847, align 4
  ret i32 %v
}
define void @set1848(i32 %v) {
  store i32 %v, ptr @g1848, align 4
  ret void
}
define i32 @get1848() {
  %v = load i32, ptr @g1848, align 4
  ret i32 %v
}
define void @set1849(i32 %v) {
  store i32 %v, ptr @g1849, align 4
  ret void
}
define i32 @get1849() {
  %v = load i32, ptr @g1849, align 4
  ret i32 %v
}
define void @set1850(i32 %v) {
  store i32 %v, ptr @g1850, align 4
  ret void
}
define i32 @get1850() {
  %v = load i32, ptr @g1850, align 4
  ret i32 %v
}
define void @set1851(i32 %v) {
  store i32 %v, ptr @g1851, align 4
  ret void
}
define i32 @get1851() {
  %v = load i32, ptr @g1851, align 4
  ret i32 %v
}
define void @set1852(i32 %v) {
  store i32 %v, ptr @g1852, align 4
  ret void
}
define i32 @get1852() {
  %v = load i32, ptr @g1852, align 4
  ret i32 %v
}
define void @set1853(i32 %v) {
  store i32 %v, ptr @g1853, align 4
  ret void
}
define i32 @get1853() {
  %v = load i32, ptr @g1853, align 4
  ret i32 %v
}
define void @set1854(i32 %v) {
  store i32 %v, ptr @g1854, align 4
  ret void
}
define i32 @get1854() {
  %v = load i32, ptr @g1854, align 4
  ret i32 %v
}
define void @set1855(i32 %v) {
  store i32 %v, ptr @g1855, align 4
  ret void
}
define i32 @get1855() {
  %v = load i32, ptr @g1855, align 4
  ret i32 %v
}
define void @set1856(i32 %v) {
  store i32 %v, ptr @g1856, align 4
  ret void
}
define i32 @get1856() {
  %v = load i32, ptr @g1856, align 4
  ret i32 %v
}
define void @set1857(i32 %v) {
  store i32 %v, ptr @g1857, align 4
  ret void
}
define i32 @get1857() {
  %v = load i32, ptr @g1857, align 4
  ret i32 %v
}
define void @set1858(i32 %v) {
  store i32 %v, ptr @g1858, align 4
  ret void
}
define i32 @get1858() {
  %v = load i32, ptr @g1858, align 4
  ret i32 %v
}
define void @set1859(i32 %v) {
  store i32 %v, ptr @g1859, align 4
  ret void
}
define i32 @get1859() {
  %v = load i32, ptr @g1859, align 4
  ret i32 %v
}
define void @set1860(i32 %v) {
  store i32 %v, ptr @g1860, align 4
  ret void
}
define i32 @get1860() {
  %v = load i32, ptr @g1860, align 4
  ret i32 %v
}
define void @set1861(i32 %v) {
  store i32 %v, ptr @g1861, align 4
  ret void
}
define i32 @get1861() {
  %v = load i32, ptr @g1861, align 4
  ret i32 %v
}
define void @set1862(i32 %v) {
  store i32 %v, ptr @g1862, align 4
  ret void
}
define i32 @get1862() {
  %v = load i32, ptr @g1862, align 4
  ret i32 %v
}
define void @set1863(i32 %v) {
  store i32 %v, ptr @g1863, align 4
  ret void
}
define i32 @get1863() {
  %v = load i32, ptr @g1863, align 4
  ret i32 %v
}
define void @set1864(i32 %v) {
  store i32 %v, ptr @g1864, align 4
  ret void
}
define i32 @get1864() {
  %v = load i32, ptr @g1864, align 4
  ret i32 %v
}
define void @set1865(i32 %v) {
  store i32 %v, ptr @g1865, align 4
  ret void
}
define i32 @get1865() {
  %v = load i32, ptr @g1865, align 4
  ret i32 %v
}
define void @set1866(i32 %v) {
  store i32 %v, ptr @g1866, align 4
  ret void
}
define i32 @get1866() {
  %v = load i32, ptr @g1866, align 4
  ret i32 %v
}
define void @set1867(i32 %v) {
  store i32 %v, ptr @g1867, align 4
  ret void
}
define i32 @get1867() {
  %v = load i32, ptr @g1867, align 4
  ret i32 %v
}
define void @set1868(i32 %v) {
  store i32 %v, ptr @g1868, align 4
  ret void
}
define i32 @get1868() {
  %v = load i32, ptr @g1868, align 4
  ret i32 %v
}
define void @set1869(i32 %v) {
  store i32 %v, ptr @g1869, align 4
  ret void
}
define i32 @get1869() {
  %v = load i32, ptr @g1869, align 4
  ret i32 %v
}
define void @set1870(i32 %v) {
  store i32 %v, ptr @g1870, align 4
  ret void
}
define i32 @get1870() {
  %v = load i32, ptr @g1870, align 4
  ret i32 %v
}
define void @set1871(i32 %v) {
  store i32 %v, ptr @g1871, align 4
  ret void
}
define i32 @get1871() {
  %v = load i32, ptr @g1871, align 4
  ret i32 %v
}
define void @set1872(i32 %v) {
  store i32 %v, ptr @g1872, align 4
  ret void
}
define i32 @get1872() {
  %v = load i32, ptr @g1872, align 4
  ret i32 %v
}
define void @set1873(i32 %v) {
  store i32 %v, ptr @g1873, align 4
  ret void
}
define i32 @get1873() {
  %v = load i32, ptr @g1873, align 4
  ret i32 %v
}
define void @set1874(i32 %v) {
  store i32 %v, ptr @g1874, align 4
  ret void
}
define i32 @get1874() {
  %v = load i32, ptr @g1874, align 4
  ret i32 %v
}
define void @set1875(i32 %v) {
  store i32 %v, ptr @g1875, align 4
  ret void
}
define i32 @get1875() {
  %v = load i32, ptr @g1875, align 4
  ret i32 %v
}
define void @set1876(i32 %v) {
  store i32 %v, ptr @g1876, align 4
  ret void
}
define i32 @get1876() {
  %v = load i32, ptr @g1876, align 4
  ret i32 %v
}
define void @set1877(i32 %v) {
  store i32 %v, ptr @g1877, align 4
  ret void
}
define i32 @get1877() {
  %v = load i32, ptr @g1877, align 4
  ret i32 %v
}
define void @set1878(i32 %v) {
  store i32 %v, ptr @g1878, align 4
  ret void
}
define i32 @get1878() {
  %v = load i32, ptr @g1878, align 4
  ret i32 %v
}
define void @set1879(i32 %v) {
  store i32 %v, ptr @g1879, align 4
  ret void
}
define i32 @get1879() {
  %v = load i32, ptr @g1879, align 4
  ret i32 %v
}
define void @set1880(i32 %v) {
  store i32 %v, ptr @g1880, align 4
  ret void
}
define i32 @get1880() {
  %v = load i32, ptr @g1880, align 4
  ret i32 %v
}
define void @set1881(i32 %v) {
  store i32 %v, ptr @g1881, align 4
  ret void
}
define i32 @get1881() {
  %v = load i32, ptr @g1881, align 4
  ret i32 %v
}
define void @set1882(i32 %v) {
  store i32 %v, ptr @g1882, align 4
  ret void
}
define i32 @get1882() {
  %v = load i32, ptr @g1882, align 4
  ret i32 %v
}
define void @set1883(i32 %v) {
  store i32 %v, ptr @g1883, align 4
  ret void
}
define i32 @get1883() {
  %v = load i32, ptr @g1883, align 4
  ret i32 %v
}
define void @set1884(i32 %v) {
  store i32 %v, ptr @g1884, align 4
  ret void
}
define i32 @get1884() {
  %v = load i32, ptr @g1884, align 4
  ret i32 %v
}
define void @set1885(i32 %v) {
  store i32 %v, ptr @g1885, align 4
  ret void
}
define i32 @get1885() {
  %v = load i32, ptr @g1885, align 4
  ret i32 %v
}
define void @set1886(i32 %v) {
  store i32 %v, ptr @g1886, align 4
  ret void
}
define i32 @get1886() {
  %v = load i32, ptr @g1886, align 4
  ret i32 %v
}
define void @set1887(i32 %v) {
  store i32 %v, ptr @g1887, align 4
  ret void
}
define i32 @get1887() {
  %v = load i32, ptr @g1887, align 4
  ret i32 %v
}
define void @set1888(i32 %v) {
  store i32 %v, ptr @g1888, align 4
  ret void
}
define i32 @get1888() {
  %v = load i32, ptr @g1888, align 4
  ret i32 %v
}
define void @set1889(i32 %v) {
  store i32 %v, ptr @g1889, align 4
  ret void
}
define i32 @get1889() {
  %v = load i32, ptr @g1889, align 4
  ret i32 %v
}
define void @set1890(i32 %v) {
  store i32 %v, ptr @g1890, align 4
  ret void
}
define i32 @get1890() {
  %v = load i32, ptr @g1890, align 4
  ret i32 %v
}
define void @set1891(i32 %v) {
  store i32 %v, ptr @g1891, align 4
  ret void
}
define i32 @get1891() {
  %v = load i32, ptr @g1891, align 4
  ret i32 %v
}
define void @set1892(i32 %v) {
  store i32 %v, ptr @g1892, align 4
  ret void
}
define i32 @get1892() {
  %v = load i32, ptr @g1892, align 4
  ret i32 %v
}
define void @set1893(i32 %v) {
  store i32 %v, ptr @g1893, align 4
  ret void
}
define i32 @get1893() {
  %v = load i32, ptr @g1893, align 4
  ret i32 %v
}
define void @set1894(i32 %v) {
  store i32 %v, ptr @g1894, align 4
  ret void
}
define i32 @get1894() {
  %v = load i32, ptr @g1894, align 4
  ret i32 %v
}
define void @set1895(i32 %v) {
  store i32 %v, ptr @g1895, align 4
  ret void
}
define i32 @get1895() {
  %v = load i32, ptr @g1895, align 4
  ret i32 %v
}
define void @set1896(i32 %v) {
  store i32 %v, ptr @g1896, align 4
  ret void
}
define i32 @get1896() {
  %v = load i32, ptr @g1896, align 4
  ret i32 %v
}
define void @set1897(i32 %v) {
  store i32 %v, ptr @g1897, align 4
  ret void
}
define i32 @get1897() {
  %v = load i32, ptr @g1897, align 4
  ret i32 %v
}
define void @set1898(i32 %v) {
  store i32 %v, ptr @g1898, align 4
  ret void
}
define i32 @get1898() {
  %v = load i32, ptr @g1898, align 4
  ret i32 %v
}
define void @set1899(i32 %v) {
  store i32 %v, ptr @g1899, align 4
  ret void
}
define i32 @get1899() {
  %v = load i32, ptr @g1899, align 4
  ret i32 %v
}
define void @set1900(i32 %v) {
  store i32 %v, ptr @g1900, align 4
  ret void
}
define i32 @get1900() {
  %v = load i32, ptr @g1900, align 4
  ret i32 %v
}
define void @set1901(i32 %v) {
  store i32 %v, ptr @g1901, align 4
  ret void
}
define i32 @get1901() {
  %v = load i32, ptr @g1901, align 4
  ret i32 %v
}
define void @set1902(i32 %v) {
  store i32 %v, ptr @g1902, align 4
  ret void
}
define i32 @get1902() {
  %v = load i32, ptr @g1902, align 4
  ret i32 %v
}
define void @set1903(i32 %v) {
  store i32 %v, ptr @g1903, align 4
  ret void
}
define i32 @get1903() {
  %v = load i32, ptr @g1903, align 4
  ret i32 %v
}
define void @set1904(i32 %v) {
  store i32 %v, ptr @g1904, align 4
  ret void
}
define i32 @get1904() {
  %v = load i32, ptr @g1904, align 4
  ret i32 %v
}
define void @set1905(i32 %v) {
  store i32 %v, ptr @g1905, align 4
  ret void
}
define i32 @get1905() {
  %v = load i32, ptr @g1905, align 4
  ret i32 %v
}
define void @set1906(i32 %v) {
  store i32 %v, ptr @g1906, align 4
  ret void
}
define i32 @get1906() {
  %v = load i32, ptr @g1906, align 4
  ret i32 %v
}
define void @set1907(i32 %v) {
  store i32 %v, ptr @g1907, align 4
  ret void
}
define i32 @get1907() {
  %v = load i32, ptr @g1907, align 4
  ret i32 %v
}
define void @set1908(i32 %v) {
  store i32 %v, ptr @g1908, align 4
  ret void
}
define i32 @get1908() {
  %v = load i32, ptr @g1908, align 4
  ret i32 %v
}
define void @set1909(i32 %v) {
  store i32 %v, ptr @g1909, align 4
  ret void
}
define i32 @get1909() {
  %v = load i32, ptr @g1909, align 4
  ret i32 %v
}
define void @set1910(i32 %v) {
  store i32 %v, ptr @g1910, align 4
  ret void
}
define i32 @get1910() {
  %v = load i32, ptr @g1910, align 4
  ret i32 %v
}
define void @set1911(i32 %v) {
  store i32 %v, ptr @g1911, align 4
  ret void
}
define i32 @get1911() {
  %v = load i32, ptr @g1911, align 4
  ret i32 %v
}
define void @set1912(i32 %v) {
  store i32 %v, ptr @g1912, align 4
  ret void
}
define i32 @get1912() {
  %v = load i32, ptr @g1912, align 4
  ret i32 %v
}
define void @set1913(i32 %v) {
  store i32 %v, ptr @g1913, align 4
  ret void
}
define i32 @get1913() {
  %v = load i32, ptr @g1913, align 4
  ret i32 %v
}
define void @set1914(i32 %v) {
  store i32 %v, ptr @g1914, align 4
  ret void
}
define i32 @get1914() {
  %v = load i32, ptr @g1914, align 4
  ret i32 %v
}
define void @set1915(i32 %v) {
  store i32 %v, ptr @g1915, align 4
  ret void
}
define i32 @get1915() {
  %v = load i32, ptr @g1915, align 4
  ret i32 %v
}
define void @set1916(i32 %v) {
  store i32 %v, ptr @g1916, align 4
  ret void
}
define i32 @get1916() {
  %v = load i32, ptr @g1916, align 4
  ret i32 %v
}
define void @set1917(i32 %v) {
  store i32 %v, ptr @g1917, align 4
  ret void
}
define i32 @get1917() {
  %v = load i32, ptr @g1917, align 4
  ret i32 %v
}
define void @set1918(i32 %v) {
  store i32 %v, ptr @g1918, align 4
  ret void
}
define i32 @get1918() {
  %v = load i32, ptr @g1918, align 4
  ret i32 %v
}
define void @set1919(i32 %v) {
  store i32 %v, ptr @g1919, align 4
  ret void
}
define i32 @get1919() {
  %v = load i32, ptr @g1919, align 4
  ret i32 %v
}
define void @set1920(i32 %v) {
  store i32 %v, ptr @g1920, align 4
  ret void
}
define i32 @get1920() {
  %v = load i32, ptr @g1920, align 4
  ret i32 %v
}
define void @set1921(i32 %v) {
  store i32 %v, ptr @g1921, align 4
  ret void
}
define i32 @get1921() {
  %v = load i32, ptr @g1921, align 4
  ret i32 %v
}
define void @set1922(i32 %v) {
  store i32 %v, ptr @g1922, align 4
  ret void
}
define i32 @get1922() {
  %v = load i32, ptr @g1922, align 4
  ret i32 %v
}
define void @set1923(i32 %v) {
  store i32 %v, ptr @g1923, align 4
  ret void
}
define i32 @get1923() {
  %v = load i32, ptr @g1923, align 4
  ret i32 %v
}
define void @set1924(i32 %v) {
  store i32 %v, ptr @g1924, align 4
  ret void
}
define i32 @get1924() {
  %v = load i32, ptr @g1924, align 4
  ret i32 %v
}
define void @set1925(i32 %v) {
  store i32 %v, ptr @g1925, align 4
  ret void
}
define i32 @get1925() {
  %v = load i32, ptr @g1925, align 4
  ret i32 %v
}
define void @set1926(i32 %v) {
  store i32 %v, ptr @g1926, align 4
  ret void
}
define i32 @get1926() {
  %v = load i32, ptr @g1926, align 4
  ret i32 %v
}
define void @set1927(i32 %v) {
  store i32 %v, ptr @g1927, align 4
  ret void
}
define i32 @get1927() {
  %v = load i32, ptr @g1927, align 4
  ret i32 %v
}
define void @set1928(i32 %v) {
  store i32 %v, ptr @g1928, align 4
  ret void
}
define i32 @get1928() {
  %v = load i32, ptr @g1928, align 4
  ret i32 %v
}
define void @set1929(i32 %v) {
  store i32 %v, ptr @g1929, align 4
  ret void
}
define i32 @get1929() {
  %v = load i32, ptr @g1929, align 4
  ret i32 %v
}
define void @set1930(i32 %v) {
  store i32 %v, ptr @g1930, align 4
  ret void
}
define i32 @get1930() {
  %v = load i32, ptr @g1930, align 4
  ret i32 %v
}
define void @set1931(i32 %v) {
  store i32 %v, ptr @g1931, align 4
  ret void
}
define i32 @get1931() {
  %v = load i32, ptr @g1931, align 4
  ret i32 %v
}
define void @set1932(i32 %v) {
  store i32 %v, ptr @g1932, align 4
  ret void
}
define i32 @get1932() {
  %v = load i32, ptr @g1932, align 4
  ret i32 %v
}
define void @set1933(i32 %v) {
  store i32 %v, ptr @g1933, align 4
  ret void
}
define i32 @get1933() {
  %v = load i32, ptr @g1933, align 4
  ret i32 %v
}
define void @set1934(i32 %v) {
  store i32 %v, ptr @g1934, align 4
  ret void
}
define i32 @get1934() {
  %v = load i32, ptr @g1934, align 4
  ret i32 %v
}
define void @set1935(i32 %v) {
  store i32 %v, ptr @g1935, align 4
  ret void
}
define i32 @get1935() {
  %v = load i32, ptr @g1935, align 4
  ret i32 %v
}
define void @set1936(i32 %v) {
  store i32 %v, ptr @g1936, align 4
  ret void
}
define i32 @get1936() {
  %v = load i32, ptr @g1936, align 4
  ret i32 %v
}
define void @set1937(i32 %v) {
  store i32 %v, ptr @g1937, align 4
  ret void
}
define i32 @get1937() {
  %v = load i32, ptr @g1937, align 4
  ret i32 %v
}
define void @set1938(i32 %v) {
  store i32 %v, ptr @g1938, align 4
  ret void
}
define i32 @get1938() {
  %v = load i32, ptr @g1938, align 4
  ret i32 %v
}
define void @set1939(i32 %v) {
  store i32 %v, ptr @g1939, align 4
  ret void
}
define i32 @get1939() {
  %v = load i32, ptr @g1939, align 4
  ret i32 %v
}
define void @set1940(i32 %v) {
  store i32 %v, ptr @g1940, align 4
  ret void
}
define i32 @get1940() {
  %v = load i32, ptr @g1940, align 4
  ret i32 %v
}
define void @set1941(i32 %v) {
  store i32 %v, ptr @g1941, align 4
  ret void
}
define i32 @get1941() {
  %v = load i32, ptr @g1941, align 4
  ret i32 %v
}
define void @set1942(i32 %v) {
  store i32 %v, ptr @g1942, align 4
  ret void
}
define i32 @get1942() {
  %v = load i32, ptr @g1942, align 4
  ret i32 %v
}
define void @set1943(i32 %v) {
  store i32 %v, ptr @g1943, align 4
  ret void
}
define i32 @get1943() {
  %v = load i32, ptr @g1943, align 4
  ret i32 %v
}
define void @set1944(i32 %v) {
  store i32 %v, ptr @g1944, align 4
  ret void
}
define i32 @get1944() {
  %v = load i32, ptr @g1944, align 4
  ret i32 %v
}
define void @set1945(i32 %v) {
  store i32 %v, ptr @g1945, align 4
  ret void
}
define i32 @get1945() {
  %v = load i32, ptr @g1945, align 4
  ret i32 %v
}
define void @set1946(i32 %v) {
  store i32 %v, ptr @g1946, align 4
  ret void
}
define i32 @get1946() {
  %v = load i32, ptr @g1946, align 4
  ret i32 %v
}
define void @set1947(i32 %v) {
  store i32 %v, ptr @g1947, align 4
  ret void
}
define i32 @get1947() {
  %v = load i32, ptr @g1947, align 4
  ret i32 %v
}
define void @set1948(i32 %v) {
  store i32 %v, ptr @g1948, align 4
  ret void
}
define i32 @get1948() {
  %v = load i32, ptr @g1948, align 4
  ret i32 %v
}
define void @set1949(i32 %v) {
  store i32 %v, ptr @g1949, align 4
  ret void
}
define i32 @get1949() {
  %v = load i32, ptr @g1949, align 4
  ret i32 %v
}
define void @set1950(i32 %v) {
  store i32 %v, ptr @g1950, align 4
  ret void
}
define i32 @get1950() {
  %v = load i32, ptr @g1950, align 4
  ret i32 %v
}
define void @set1951(i32 %v) {
  store i32 %v, ptr @g1951, align 4
  ret void
}
define i32 @get1951() {
  %v = load i32, ptr @g1951, align 4
  ret i32 %v
}
define void @set1952(i32 %v) {
  store i32 %v, ptr @g1952, align 4
  ret void
}
define i32 @get1952() {
  %v = load i32, ptr @g1952, align 4
  ret i32 %v
}
define void @set1953(i32 %v) {
  store i32 %v, ptr @g1953, align 4
  ret void
}
define i32 @get1953() {
  %v = load i32, ptr @g1953, align 4
  ret i32 %v
}
define void @set1954(i32 %v) {
  store i32 %v, ptr @g1954, align 4
  ret void
}
define i32 @get1954() {
  %v = load i32, ptr @g1954, align 4
  ret i32 %v
}
define void @set1955(i32 %v) {
  store i32 %v, ptr @g1955, align 4
  ret void
}
define i32 @get1955() {
  %v = load i32, ptr @g1955, align 4
  ret i32 %v
}
define void @set1956(i32 %v) {
  store i32 %v, ptr @g1956, align 4
  ret void
}
define i32 @get1956() {
  %v = load i32, ptr @g1956, align 4
  ret i32 %v
}
define void @set1957(i32 %v) {
  store i32 %v, ptr @g1957, align 4
  ret void
}
define i32 @get1957() {
  %v = load i32, ptr @g1957, align 4
  ret i32 %v
}
define void @set1958(i32 %v) {
  store i32 %v, ptr @g1958, align 4
  ret void
}
define i32 @get1958() {
  %v = load i32, ptr @g1958, align 4
  ret i32 %v
}
define void @set1959(i32 %v) {
  store i32 %v, ptr @g1959, align 4
  ret void
}
define i32 @get1959() {
  %v = load i32, ptr @g1959, align 4
  ret i32 %v
}
define void @set1960(i32 %v) {
  store i32 %v, ptr @g1960, align 4
  ret void
}
define i32 @get1960() {
  %v = load i32, ptr @g1960, align 4
  ret i32 %v
}
define void @set1961(i32 %v) {
  store i32 %v, ptr @g1961, align 4
  ret void
}
define i32 @get1961() {
  %v = load i32, ptr @g1961, align 4
  ret i32 %v
}
define void @set1962(i32 %v) {
  store i32 %v, ptr @g1962, align 4
  ret void
}
define i32 @get1962() {
  %v = load i32, ptr @g1962, align 4
  ret i32 %v
}
define void @set1963(i32 %v) {
  store i32 %v, ptr @g1963, align 4
  ret void
}
define i32 @get1963() {
  %v = load i32, ptr @g1963, align 4
  ret i32 %v
}
define void @set1964(i32 %v) {
  store i32 %v, ptr @g1964, align 4
  ret void
}
define i32 @get1964() {
  %v = load i32, ptr @g1964, align 4
  ret i32 %v
}
define void @set1965(i32 %v) {
  store i32 %v, ptr @g1965, align 4
  ret void
}
define i32 @get1965() {
  %v = load i32, ptr @g1965, align 4
  ret i32 %v
}
define void @set1966(i32 %v) {
  store i32 %v, ptr @g1966, align 4
  ret void
}
define i32 @get1966() {
  %v = load i32, ptr @g1966, align 4
  ret i32 %v
}
define void @set1967(i32 %v) {
  store i32 %v, ptr @g1967, align 4
  ret void
}
define i32 @get1967() {
  %v = load i32, ptr @g1967, align 4
  ret i32 %v
}
define void @set1968(i32 %v) {
  store i32 %v, ptr @g1968, align 4
  ret void
}
define i32 @get1968() {
  %v = load i32, ptr @g1968, align 4
  ret i32 %v
}
define void @set1969(i32 %v) {
  store i32 %v, ptr @g1969, align 4
  ret void
}
define i32 @get1969() {
  %v = load i32, ptr @g1969, align 4
  ret i32 %v
}
define void @set1970(i32 %v) {
  store i32 %v, ptr @g1970, align 4
  ret void
}
define i32 @get1970() {
  %v = load i32, ptr @g1970, align 4
  ret i32 %v
}
define void @set1971(i32 %v) {
  store i32 %v, ptr @g1971, align 4
  ret void
}
define i32 @get1971() {
  %v = load i32, ptr @g1971, align 4
  ret i32 %v
}
define void @set1972(i32 %v) {
  store i32 %v, ptr @g1972, align 4
  ret void
}
define i32 @get1972() {
  %v = load i32, ptr @g1972, align 4
  ret i32 %v
}
define void @set1973(i32 %v) {
  store i32 %v, ptr @g1973, align 4
  ret void
}
define i32 @get1973() {
  %v = load i32, ptr @g1973, align 4
  ret i32 %v
}
define void @set1974(i32 %v) {
  store i32 %v, ptr @g1974, align 4
  ret void
}
define i32 @get1974() {
  %v = load i32, ptr @g1974, align 4
  ret i32 %v
}
define void @set1975(i32 %v) {
  store i32 %v, ptr @g1975, align 4
  ret void
}
define i32 @get1975() {
  %v = load i32, ptr @g1975, align 4
  ret i32 %v
}
define void @set1976(i32 %v) {
  store i32 %v, ptr @g1976, align 4
  ret void
}
define i32 @get1976() {
  %v = load i32, ptr @g1976, align 4
  ret i32 %v
}
define void @set1977(i32 %v) {
  store i32 %v, ptr @g1977, align 4
  ret void
}
define i32 @get1977() {
  %v = load i32, ptr @g1977, align 4
  ret i32 %v
}
define void @set1978(i32 %v) {
  store i32 %v, ptr @g1978, align 4
  ret void
}
define i32 @get1978() {
  %v = load i32, ptr @g1978, align 4
  ret i32 %v
}
define void @set1979(i32 %v) {
  store i32 %v, ptr @g1979, align 4
  ret void
}
define i32 @get1979() {
  %v = load i32, ptr @g1979, align 4
  ret i32 %v
}
define void @set1980(i32 %v) {
  store i32 %v, ptr @g1980, align 4
  ret void
}
define i32 @get1980() {
  %v = load i32, ptr @g1980, align 4
  ret i32 %v
}
define void @set1981(i32 %v) {
  store i32 %v, ptr @g1981, align 4
  ret void
}
define i32 @get1981() {
  %v = load i32, ptr @g1981, align 4
  ret i32 %v
}
define void @set1982(i32 %v) {
  store i32 %v, ptr @g1982, align 4
  ret void
}
define i32 @get1982() {
  %v = load i32, ptr @g1982, align 4
  ret i32 %v
}
define void @set1983(i32 %v) {
  store i32 %v, ptr @g1983, align 4
  ret void
}
define i32 @get1983() {
  %v = load i32, ptr @g1983, align 4
  ret i32 %v
}
define void @set1984(i32 %v) {
  store i32 %v, ptr @g1984, align 4
  ret void
}
define i32 @get1984() {
  %v = load i32, ptr @g1984, align 4
  ret i32 %v
}
define void @set1985(i32 %v) {
  store i32 %v, ptr @g1985, align 4
  ret void
}
define i32 @get1985() {
  %v = load i32, ptr @g1985, align 4
  ret i32 %v
}
define void @set1986(i32 %v) {
  store i32 %v, ptr @g1986, align 4
  ret void
}
define i32 @get1986() {
  %v = load i32, ptr @g1986, align 4
  ret i32 %v
}
define void @set1987(i32 %v) {
  store i32 %v, ptr @g1987, align 4
  ret void
}
define i32 @get1987() {
  %v = load i32, ptr @g1987, align 4
  ret i32 %v
}
define void @set1988(i32 %v) {
  store i32 %v, ptr @g1988, align 4
  ret void
}
define i32 @get1988() {
  %v = load i32, ptr @g1988, align 4
  ret i32 %v
}
define void @set1989(i32 %v) {
  store i32 %v, ptr @g1989, align 4
  ret void
}
define i32 @get1989() {
  %v = load i32, ptr @g1989, align 4
  ret i32 %v
}
define void @set1990(i32 %v) {
  store i32 %v, ptr @g1990, align 4
  ret void
}
define i32 @get1990() {
  %v = load i32, ptr @g1990, align 4
  ret i32 %v
}
define void @set1991(i32 %v) {
  store i32 %v, ptr @g1991, align 4
  ret void
}
define i32 @get1991() {
  %v = load i32, ptr @g1991, align 4
  ret i32 %v
}
define void @set1992(i32 %v) {
  store i32 %v, ptr @g1992, align 4
  ret void
}
define i32 @get1992() {
  %v = load i32, ptr @g1992, align 4
  ret i32 %v
}
define void @set1993(i32 %v) {
  store i32 %v, ptr @g1993, align 4
  ret void
}
define i32 @get1993() {
  %v = load i32, ptr @g1993, align 4
  ret i32 %v
}
define void @set1994(i32 %v) {
  store i32 %v, ptr @g1994, align 4
  ret void
}
define i32 @get1994() {
  %v = load i32, ptr @g1994, align 4
  ret i32 %v
}
define void @set1995(i32 %v) {
  store i32 %v, ptr @g1995, align 4
  ret void
}
define i32 @get1995() {
  %v = load i32, ptr @g1995, align 4
  ret i32 %v
}
define void @set1996(i32 %v) {
  store i32 %v, ptr @g1996, align 4
  ret void
}
define i32 @get1996() {
  %v = load i32, ptr @g1996, align 4
  ret i32 %v
}
define void @set1997(i32 %v) {
  store i32 %v, ptr @g1997, align 4
  ret void
}
define i32 @get1997() {
  %v = load i32, ptr @g1997, align 4
  ret i32 %v
}
define void @set1998(i32 %v) {
  store i32 %v, ptr @g1998, align 4
  ret void
}
define i32 @get1998() {
  %v = load i32, ptr @g1998, align 4
  ret i32 %v
}
define void @set1999(i32 %v) {
  store i32 %v, ptr @g1999, align 4
  ret void
}
define i32 @get1999() {
  %v = load i32, ptr @g1999, align 4
  ret i32 %v
}

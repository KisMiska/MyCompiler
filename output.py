adatok_0 = [0] * 5
n_0 = 12.12
i_0 = 11 + 11.0
j_0 = 0
temp_0 = 0
adatok_0[0] = 1.0 + 1
adatok_0[1] = 34
adatok_0[2] = 25
adatok_0[3] = 12
adatok_0[4] = 22
print(adatok_0[0])
i2_ERROR = 0
while i_0 < n_0:
    j_0 = 0
    limit_1 = n_0 - i_0 - 1
    while j_0 < limit_1:
        a_2 = adatok_0[j_0]
        b_2 = adatok_0[j_0 + 1]
        if a_2 > b_2:
            ideiglenes_3 = adatok_0[j_0]
            adatok_0[j_0] = adatok_0[j_0 + 1]
            adatok_0[j_0 + 1] = ideiglenes_3
        j_0 = j_0 + 1
    i_0 = i_0 + 1
print(adatok_0[0])
print(adatok_0)
osszeg_0 = 0.0
i_0 = 0
while i_0 < n_0:
    osszeg_0 = osszeg_0 + adatok_0[i_0]
    i_0 = i_0 + 1
atlag_0 = osszeg_0 / float(n_0)
print(osszeg_0)
print(atlag_0)

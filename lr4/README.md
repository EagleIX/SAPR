# ЛР4. APB-регистры в системе Nios II на DE1

Орлов Дмитрий Владимирович, группа М3О-410Б-23, номер в списке 15. Четыре регистра APB из ЛР2 подключены к процессорной системе из ЛР3 через мост Avalon-MM → APB. Программа Nios II проверяет запись и чтение регистров, а HEX1–HEX0 показывают младший байт выбранного значения.

- [Отчёт с результатами проверки на плате](Орлов_ДВ_М3О_410_2023_САПР_ЛР_4_DE1.docx)
- [Видео проверки APB-регистров на DE1 (MP4, 40 с)](media/apb-de1.mp4)
- [Проект Quartus](lab4.qpf), [схема Qsys](nios_system.qsys) и [программа Nios II](software/lab4/lab4.c)
- [Ограничения тактирования](timing.sdc), [отчёт Fitter по ресурсам](output_files/lab4.fit.rpt) и [отчёт TimeQuest по таймингам](output_files/lab4.sta.rpt)
- [Конфигурация ПЛИС](output_files/lab4.sof) и [программа для загрузки на Nios II](software/lab4/lab4.elf)

## Проверка

Для сборки аппаратной части откройте `lab4.qpf` в Quartus II 13.0 SP1. Для сборки программы выполните `make -C software/lab4` из папки `lr4` в Nios II Command Shell. Если схема Qsys генерируется заново, обновите BSP из нового `nios_system.sopcinfo` и пересоберите оба образа.

В ModelSim-Altera откройте папку `sim` и выполните `do run_modelsim.do`. Ожидаются 10 строк `OK` и итог `TEST PASSED`.

Для запуска на DE1 подключите USB-Blaster. Из папки `lr4` в Nios II Command Shell выполните:

```sh
nios2-configure-sof output_files/lab4.sof
nios2-download -g software/lab4/lab4.elf
nios2-terminal
```

В терминале появятся 6 строк `OK` и `TEST PASSED`. Кнопка KEY1 записывает положение SW7–SW0 в первый регистр, KEY2 загружает четыре значения из задания, а KEY3 последовательно выбирает регистры для чтения.

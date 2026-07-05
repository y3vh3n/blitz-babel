! wn8.f90 — калькулятор рейтинга WN8 по стандартной формуле сообщества (XVM).
!
! WN8 не считается по "сырым" средним показателям напрямую — только через
! отношение к "ожидаемым" (expected) значениям конкретного танка. Эти
! expected-значения публикуются как общий JSON/CSV (historically —
! wnefficiency.net expected values), обновляются по мере переоценки
! техники, и это отдельный датасет, который сервис должен подгружать сам
! (см. docs/architecture.md) — тут жёстко зашита сама формула, а не база
! танков.
!
! Вызов:
!   wn8_calc <avgDmg> <expDmg> <avgFrag> <expFrag> <avgSpot> <expSpot> \
!            <avgDef> <expDef> <avgWinRate> <expWinRate>
! Все аргументы — вещественные числа. Печатает одно число: WN8.

program wn8_calc
    implicit none
    real(8) :: avgDmg, expDmg, avgFrag, expFrag, avgSpot, expSpot
    real(8) :: avgDef, expDef, avgWin, expWin
    real(8) :: rDamage, rFrag, rSpot, rDef, rWin
    real(8) :: rDamageC, rFragC, rSpotC, rDefC, rWinC
    real(8) :: wn8
    character(len=32) :: buf
    integer :: i

    if (command_argument_count() /= 10) then
        write(0,*) 'usage: wn8_calc avgDmg expDmg avgFrag expFrag ', &
                    'avgSpot expSpot avgDef expDef avgWinRate expWinRate'
        stop 1
    end if

    call get_command_argument(1, buf); read(buf,*) avgDmg
    call get_command_argument(2, buf); read(buf,*) expDmg
    call get_command_argument(3, buf); read(buf,*) avgFrag
    call get_command_argument(4, buf); read(buf,*) expFrag
    call get_command_argument(5, buf); read(buf,*) avgSpot
    call get_command_argument(6, buf); read(buf,*) expSpot
    call get_command_argument(7, buf); read(buf,*) avgDef
    call get_command_argument(8, buf); read(buf,*) expDef
    call get_command_argument(9, buf); read(buf,*) avgWin
    call get_command_argument(10, buf); read(buf,*) expWin

    rDamage = avgDmg / expDmg
    rFrag   = avgFrag / expFrag
    rSpot   = avgSpot / expSpot
    rDef    = avgDef / expDef
    rWin    = avgWin / expWin

    rDamageC = max(0.0d0, (rDamage - 0.22d0) / (1.0d0 - 0.22d0))
    rWinC    = max(0.0d0, (rWin    - 0.71d0) / (1.0d0 - 0.71d0))
    rFragC   = max(0.0d0, min(rDamageC + 0.2d0,  (rFrag - 0.12d0) / (1.0d0 - 0.12d0)))
    rSpotC   = max(0.0d0, min(rDamageC + 0.1d0,  (rSpot - 0.38d0) / (1.0d0 - 0.38d0)))
    rDefC    = max(0.0d0, min(rDamageC + 0.1d0,  (rDef  - 0.10d0) / (1.0d0 - 0.10d0)))

    wn8 = 980.0d0 * rDamageC &
        + 210.0d0 * rDamageC * rFragC &
        + 155.0d0 * rFragC   * rSpotC &
        + 75.0d0  * rDefC    * rFragC &
        + 145.0d0 * min(1.8d0, rWinC)

    write(*, '(I0)') nint(wn8)

end program wn8_calc

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tonkatsu_box/shared/theme/app_colors.dart';
import 'package:tonkatsu_box/shared/theme/app_surface.dart';

void main() {
  group('AppSurface', () {
    tearDown(() {
      AppSurface.skin = AppSkin.glass;
      AppColors.palette = AppPalette.dark;
    });

    test('классика на светлой палитре красит панель её surface', () {
      AppSurface.skin = AppSkin.classic;
      AppColors.palette = AppPalette.sakura;

      expect(AppSurface.panelFill(), AppPalette.sakura.surface);
      expect(AppSurface.tileFill(), AppPalette.sakura.surface);
      expect(AppSurface.panelEdge(), AppPalette.sakura.surfaceBorder);
    });

    test('стекло на тёмной палитре даёт чёрный фрост с альфой скина', () {
      AppSurface.skin = AppSkin.glass;
      AppColors.palette = AppPalette.dark;

      expect(
        AppSurface.panelFill(),
        Colors.black.withAlpha(glassSkin.panelFrost.dark),
      );
      expect(AppSurface.tileFill().a, lessThan(1));
    });

    test('стекло на светлой палитре даёт белый фрост', () {
      AppSurface.skin = AppSkin.glass;
      AppColors.palette = AppPalette.sakura;

      expect(
        AppSurface.panelFill(),
        Colors.white.withAlpha(glassSkin.panelFrost.light),
      );
    });

    test('should wash a picture with the palette background per skin', () {
      AppSurface.skin = AppSkin.glass;
      AppColors.palette = AppPalette.sakura;
      expect(
        AppSurface.wallpaperWash(),
        AppPalette.sakura.background.withAlpha(glassSkin.wallpaperWash.light),
      );

      AppColors.palette = AppPalette.dark;
      expect(
        AppSurface.wallpaperWash(),
        AppPalette.dark.background.withAlpha(glassSkin.wallpaperWash.dark),
      );

      AppSurface.skin = AppSkin.classic;
      expect(AppSurface.wallpaperWash().a, 0);
    });

    test('should report liquid glass from the active skin', () {
      AppSurface.skin = AppSkin.glass;
      expect(AppSurface.liquidGlass, isTrue);

      AppSurface.skin = AppSkin.classic;
      expect(AppSurface.liquidGlass, isFalse);
    });

    test('явная палитра побеждает активную', () {
      AppSurface.skin = AppSkin.classic;
      AppColors.palette = AppPalette.dark;

      expect(
        AppSurface.panelFill(AppPalette.sakura),
        AppPalette.sakura.surface,
      );
    });

    test('should give chips their own density per palette brightness', () {
      AppSurface.skin = AppSkin.glass;

      AppColors.palette = AppPalette.dark;
      expect(
        AppSurface.chipFill(),
        AppPalette.dark.surface.withAlpha(glassSkin.chipAlpha.dark),
      );

      AppColors.palette = AppPalette.sakura;
      expect(
        AppSurface.chipFill(),
        AppPalette.sakura.surface.withAlpha(glassSkin.chipAlpha.light),
      );
    });

    test('should keep a floating panel translucent', () {
      AppSurface.skin = AppSkin.glass;
      AppColors.palette = AppPalette.dark;

      expect(AppSurface.floatingFill().a, lessThan(1));
    });

    test('плитка на картинке остаётся полупрозрачной в классике', () {
      AppSurface.skin = AppSkin.classic;
      AppColors.palette = AppPalette.dark;

      expect(AppSurface.tileFill().a, 1);
      expect(AppSurface.pictureTileFill().a, lessThan(1));
    });

    test('плитка на картинке в стекле совпадает с обычной плиткой', () {
      AppSurface.skin = AppSkin.glass;
      AppColors.palette = AppPalette.dark;

      expect(AppSurface.pictureTileFill(), AppSurface.tileFill());
    });

    test('шторка берёт глубину из скина, а оттенок из палитры', () {
      AppSurface.skin = AppSkin.classic;
      AppColors.palette = AppPalette.dark;
      final Color classic = AppSurface.barrier();
      expect(
        classic,
        AppPalette.dark.barrier.withAlpha(classicSkin.barrierAlpha.dark),
      );

      AppSurface.skin = AppSkin.glass;
      final Color glass = AppSurface.barrier();
      expect(
        glass,
        AppPalette.dark.barrier.withAlpha(glassSkin.barrierAlpha.dark),
      );
      expect(glass.a, lessThan(classic.a));
    });

    test('glass washes the page pale under dark text', () {
      AppSurface.skin = AppSkin.glass;
      AppColors.palette = AppPalette.sakura;

      expect(
        AppSurface.barrier(),
        AppPalette.sakura.background.withAlpha(glassSkin.barrierAlpha.light),
      );
    });

    test('an opaque skin keeps dimming the page on a light palette', () {
      AppSurface.skin = AppSkin.classic;
      AppColors.palette = AppPalette.sakura;

      expect(
        AppSurface.barrier(),
        AppPalette.sakura.barrier.withAlpha(classicSkin.barrierAlpha.light),
      );
    });

    test('геттеры размеров читают активный скин', () {
      AppSurface.skin = AppSkin.classic;
      expect(AppSurface.frameGap, 0);
      expect(AppSurface.modalBlurSigma, 0);
      expect(AppSurface.tileShadow, isFalse);

      AppSurface.skin = AppSkin.glass;
      expect(AppSurface.frameGap, glassSkin.frameGap);
      expect(AppSurface.tileShadow, isTrue);
    });
  });
}

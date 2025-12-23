import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/visitor2.dart';

import '../model/annotations.dart';

class LibraryVisitor extends RecursiveElementVisitor2 {
  Map<String, ClassElement> visitedPublicClassElements = {};
  Map<String, ClassElement> visitedPublicAnnotatedClassElements = {};
  Map<String, EnumElement> visitedPublicAnnotatedEnumElements = {};
  Map<String, LibraryElement?> visitedLibraries = {};

  final _annotationClassName = jsonSerializable.runtimeType.toString();
  String? packageName;

  LibraryVisitor(this.packageName);

  List<InterfaceElement> get visitedPublicAnnotatedElements {
    return [
      ...visitedPublicAnnotatedClassElements.values,
      ...visitedPublicAnnotatedEnumElements.values
    ];
  }

  @override
  void visitLibraryElement(LibraryElement element) {
    final identifier = element.uri.toString();
    if (visitedLibraries.containsKey(identifier)) {
      return;
    }
    visitedLibraries.putIfAbsent(identifier, () => element);

    for (var import in element.firstFragment.libraryImports) {
      _visitLibrary(import.importedLibrary);
    }
    for (var export in element.firstFragment.libraryExports) {
      _visitLibrary(export.exportedLibrary);
    }

    super.visitLibraryElement(element);
  }

  @override
  void visitClassElement(ClassElement element) {
    if (!element.isPrivate &&
        !visitedPublicClassElements.containsKey(element.displayName)) {
      visitedPublicClassElements.putIfAbsent(
          element.displayName, () => element);
      if (element.metadata.annotations.any((meta) {
        final element = meta.element;
        if (element is ConstructorElement) {
          return element.enclosingElement.name == 'JsonSerializable';
        } else if (element is PropertyAccessorElement) {
          return element.variable.type
                  .getDisplayString(withNullability: false) ==
              'JsonSerializable';
        }
        return false;
      })) {
        visitedPublicAnnotatedClassElements.putIfAbsent(
            element.displayName, () => element);
      }
    }
    super.visitClassElement(element);
  }

  @override
  void visitEnumElement(EnumElement element) {
    if (!element.isPrivate &&
        !visitedPublicAnnotatedEnumElements.containsKey(element.displayName)) {
      if (element.metadata.annotations.any((meta) {
        final element = meta.element;
        if (element is ConstructorElement) {
          return element.enclosingElement.name == 'JsonSerializable';
        } else if (element is PropertyAccessorElement) {
          return element.variable.type
                  .getDisplayString(withNullability: false) ==
              'JsonSerializable';
        }
        return false;
      })) {
        visitedPublicAnnotatedEnumElements.putIfAbsent(
            element.displayName, () => element);
      }
    }
    super.visitEnumElement(element);
  }

  void _visitLibrary(LibraryElement? element) {
    final identifier = element?.uri.toString();
    if (identifier != null &&
        !visitedLibraries.containsKey(identifier) &&
        (identifier.startsWith('asset:') ||
            identifier.startsWith(packageName!))) {
      element?.visitChildren(this);
    }
  }
}

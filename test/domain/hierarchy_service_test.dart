import 'package:flutter_test/flutter_test.dart';
import 'package:teamtasks/domain/services/hierarchy_service.dart';

void main() {
  group('HierarchyService', () {
    const roles = ['ceo', 'lead', 'dev', 'intern', 'other'];

    test('getDescendantRoles returns direct and indirect subordinates', () {
      const scheme = {
        'lead': 'ceo',
        'dev': 'lead',
        'intern': 'dev',
      };

      expect(
        HierarchyService.getDescendantRoles(
          'ceo',
          allRoleIds: roles,
          scheme: scheme,
        ),
        {'lead', 'dev', 'intern'},
      );
      expect(
        HierarchyService.getDescendantRoles(
          'lead',
          allRoleIds: roles,
          scheme: scheme,
        ),
        {'dev', 'intern'},
      );
      expect(
        HierarchyService.getDescendantRoles(
          'intern',
          allRoleIds: roles,
          scheme: scheme,
        ),
        isEmpty,
      );
      expect(
        HierarchyService.getDescendantRoles(
          null,
          allRoleIds: roles,
          scheme: scheme,
        ),
        isEmpty,
      );
    });

    test('getDescendantRoles terminates cleanly when scheme has a cycle', () {
      const cyclicScheme = {
        'lead': 'ceo',
        'dev': 'lead',
        'ceo': 'dev', // 3-node cycle
        'intern': 'intern', // self-loop
      };

      expect(
        HierarchyService.getDescendantRoles(
          'ceo',
          allRoleIds: roles,
          scheme: cyclicScheme,
        ),
        {'lead', 'dev'},
      );
    });

    test('wouldCreateCycle detects self-loops, 2-node, and 3-node cycles', () {
      const scheme = {
        'lead': 'ceo',
        'dev': 'lead',
      };

      expect(HierarchyService.wouldCreateCycle('ceo', null, scheme), isFalse);
      expect(HierarchyService.wouldCreateCycle('ceo', 'ceo', scheme), isTrue);
      // lead -> ceo already, so ceo -> lead creates a 2-node cycle
      expect(HierarchyService.wouldCreateCycle('ceo', 'lead', scheme), isTrue);
      // dev -> lead -> ceo already, so ceo -> dev creates a 3-node cycle
      expect(HierarchyService.wouldCreateCycle('ceo', 'dev', scheme), isTrue);
      // other -> dev is valid (other -> dev -> lead -> ceo)
      expect(
        HierarchyService.wouldCreateCycle('other', 'dev', scheme),
        isFalse,
      );
    });

    test('findParentRole and getAncestorChain handle normal and cyclic chains', () {
      const scheme = {
        'lead': 'ceo',
        'dev': 'lead',
        'intern': 'dev',
      };

      expect(HierarchyService.findParentRole('dev', scheme), 'lead');
      expect(HierarchyService.findParentRole('ceo', scheme), isNull);
      expect(
        HierarchyService.getAncestorChain('intern', scheme),
        ['dev', 'lead', 'ceo'],
      );
    });
  });
}

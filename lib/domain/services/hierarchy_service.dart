/// Cycle-safe role hierarchy operations for workspace org charts (`scheme`).
///
/// `scheme` maps `childRoleId -> managerRoleId`.
abstract final class HierarchyService {
  /// Returns all role IDs strictly below [roleId] in [scheme].
  ///
  /// Uses a visited set per traversal so corrupted or cyclic schemes never
  /// cause infinite loops.
  static Set<String> getDescendantRoles(
    String? roleId, {
    required Iterable<String> allRoleIds,
    required Map<String, String> scheme,
  }) {
    if (roleId == null) return const {};

    final descendants = <String>{};
    for (final candidate in allRoleIds) {
      if (candidate == roleId) continue;
      final visited = <String>{candidate};
      String? current = candidate;
      while (true) {
        final parent = scheme[current];
        if (parent == null) break;
        if (parent == roleId) {
          descendants.add(candidate);
          break;
        }
        if (!visited.add(parent)) {
          // Cycle detected; stop walking this branch.
          break;
        }
        current = parent;
      }
    }
    return descendants;
  }

  /// Returns `true` if setting `scheme[roleId] = candidateManagerId` would
  /// introduce a direct self-loop or an N-node cycle.
  static bool wouldCreateCycle(
    String roleId,
    String? candidateManagerId,
    Map<String, String> scheme,
  ) {
    if (candidateManagerId == null) return false;
    if (roleId == candidateManagerId) return true;

    final visited = <String>{roleId};
    String? current = candidateManagerId;
    while (current != null) {
      if (!visited.add(current)) return true;
      current = scheme[current];
    }
    return false;
  }

  /// Returns the direct manager role ID for [roleId], ignoring self-links.
  static String? findParentRole(String? roleId, Map<String, String> scheme) {
    if (roleId == null) return null;
    final parent = scheme[roleId];
    if (parent == null || parent == roleId) return null;
    return parent;
  }

  /// Returns the ordered list of ancestor role IDs above [roleId], nearest first.
  static List<String> getAncestorChain(
    String roleId,
    Map<String, String> scheme,
  ) {
    final chain = <String>[];
    final visited = <String>{roleId};
    String? current = scheme[roleId];
    while (current != null && visited.add(current)) {
      chain.add(current);
      current = scheme[current];
    }
    return chain;
  }
}

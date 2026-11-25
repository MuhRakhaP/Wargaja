class RoleHelper {
  static String getDisplayName(String role) {
    switch (role) {
      case 'admin':
        return 'Admin';
      case 'ketua_rt':
        return 'Ketua RT';
      case 'ketua_rw':
        return 'Ketua RW';
      case 'secretary':
        return 'Sekretaris';
      case 'treasurer':
        return 'Bendahara';
      case 'resident':
        return 'Warga';
      // New pengurus assignment jabatan strings
      case 'admin_rt':
        return 'Admin RT';
      case 'bendahara_rt':
        return 'Bendahara RT';
      case 'sekretaris_rt':
        return 'Sekretaris RT';
      case 'admin_rw':
        return 'Admin RW';
      case 'bendahara_rw':
        return 'Bendahara RW';
      case 'sekretaris_rw':
        return 'Sekretaris RW';
      case 'security':
        return 'Security';
      default:
        return 'Warga';
    }
  }
}

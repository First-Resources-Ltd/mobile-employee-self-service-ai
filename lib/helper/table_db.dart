class TableDb {
  List<String> lsTable = [];

  List<String> getTable() {
    lsTable.add('''
            CREATE TABLE User (
            id INTEGER PRIMARY KEY,
            nik TEXT NOT NULL,
            username TEXT NOT NULL,
            email TEXT NULL,
            ktp TEXT NULL,
            jenis_kelamin TEXT NULL,
            nama TEXT NOT NULL,
            current_pass TEXT NOT NULL,
            active INTEGER NOT NULL DEFAULT 0,
            change_password NOT NULL DEFAULT 0,
            photo LONGTEXT NULL,
            superior_01 TEXT NULL,
            superior_02 TEXT NULL,
            is_access_region INTEGER NOT NULL DEFAULT 0
          )
          ''');

    lsTable.add('''
            CREATE TABLE CurrentJob (
            id INTEGER PRIMARY KEY,
            nik TEXT NOT NULL,
            kode_perusahaan TEXT NOT NULL,
            nama_perusahaan TEXT NOT NULL,
            group_organisasi TEXT NULL,
            kode_organisasi TEXT NOT NULL,
            nama_organisasi TEXT NOT NULL,
            kode_jabatan TEXT NOT NULL,
            nama_jabatan TEXT NOT NULL,
            kode_tingkat_jabatan TEXT NOT NULL,
            nama_tingkat_jabatan TEXT NOT NULL,
            kode_status_karyawan TEXT NOT NULL,
            nama_status_karyawan TEXT NOT NULL,
            kode_lokasi TEXT NOT NULL,
            nama_lokasi TEXT NOT NULL,
            nama_detail_lokasi TEXT NOT NULL,
            city_code TEXT NOT NULL,
            kode_wilayah TEXT NULL

          )
          ''');

    lsTable.add('''
            CREATE TABLE Wifi (
            wifi_code TEXT PRIMARY KEY,
            wifi_company_group TEXT NOT NULL,
            wifi_company_region TEXT NOT NULL,
            wifi_company_code TEXT NOT NULL,
            wifi_location_code TEXT NULL,
            wifi_name TEXT NOT NULL,
            wifi_mac_addr TEXT NOT NULL,
            wifi_latitude TEXT NULL,
            wifi_longitude TEXT NULL,
            wifi_ip_type TEXT NULL,
            wifi_ipv4_public TEXT NULL,
            is_active TEXT NOT NULL DEFAULT 1

          )
          ''');

    lsTable.add('''
            CREATE TABLE ToDoList (
            id TEXT PRIMARY KEY,
            nik TEXT NOT NULL,
            task TEXT NOT NULL,
            important INTEGER NOT NULL DEFAULT 0,
            created_at DATETIME NOT NULL,
            completed_at DATETIME NULL,
            notes TEXT NULL,
            is_upload INTEGER NOT NULL DEFAULT 0,
            task_index INTEGER NOT NULL DEFAULT 0
          )
          ''');

    lsTable.add('''
            CREATE TABLE AttendanceIn (
            attendance_date DATETIME PRIMARY KEY,
            nik TEXT NULL,
            name TEXT NULL,
            job_title TEXT NULL,
            user_wifi_mac_addr TEXT NULL,
            user_local_ip TEXT NULL,
            user_public_ip TEXT NULL,
            user_latitude TEXT NULL,
            user_longitude TEXT NULL,
            user_in TEXT NULL,
            wifi_ip TEXT NULL,
            wifi_name TEXT NULL,
            wifi_mac_addr TEXT NULL,
            time_zone_offset TEXT NULL
          )
          ''');

    lsTable.add('''
            CREATE TABLE AttendanceOut (
            attendance_date DATETIME PRIMARY KEY,
            nik TEXT NULL,
            user_out TEXT NULL,
            time_zone_offset TEXT NULL
          )
          ''');

    lsTable.add('''
            CREATE TABLE News (
            ID TEXT PRIMARY KEY
          )
          ''');

    return lsTable;
  }
}

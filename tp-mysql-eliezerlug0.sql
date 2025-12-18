/*
TRABAJO PRACTICO SQL : ELUGO
1.CREACION DE LA BASE DE DATOS
*/

CREATE DATABASE veterinaria_patitas_felices;
USE veterinaria_patitas_felices;

/*
2. CREACION DE LAS TABLAS: DUENOS, MASCOTAS, VETERINARIOS E HISTORIAL CLINICO
SE CREA SUFIJO A LOS CAMPOS PARA SABER CUAL ES EL TIPO DE DATOS.
SE CREAN COMENTARIOS PARA IDENTICAR CADA CAMPO
SE AGREGAN CONSTRAINT SEGUN EL ENUNCIADO DE CADA TABLA
SE CREAN LOS INDICES
*/

CREATE TABLE duenos (
    nid_dueno INT PRIMARY KEY AUTO_INCREMENT COMMENT 'id unico para el dueno',
    snombre VARCHAR(50) NOT NULL COMMENT 'nombre del dueno',
    sapellido VARCHAR(50) NOT NULL COMMENT 'apellido del dueno',
    stelefono VARCHAR(20) NOT NULL COMMENT 'telefono del dueno',
    sdireccion VARCHAR(100) COMMENT 'direccion del dueno de la mascota'
) COMMENT 'tabla con la info del dueno de la mascota';


CREATE TABLE mascotas (
    nid_mascota INT PRIMARY KEY AUTO_INCREMENT COMMENT 'identificador unico y autoincremental de la mascota.',
    snombre VARCHAR(50) NOT NULL COMMENT 'nombre de la mascota.',
    sespecie VARCHAR(30) NOT NULL COMMENT 'tipo de animal (ej: perro, gato, pez).',
    dfecha_nacimiento DATE NULL COMMENT 'fecha de nacimiento de la mascota (puede ser desconocida).',
    nid_dueno INT NOT NULL COMMENT 'clave foranea que enlaza con el id del dueno en la tabla duenos.',
    
    FOREIGN KEY (nid_dueno) REFERENCES duenos(nid_dueno)
        
) COMMENT='tabla que almacena la informacion de las mascotas y su dueno asociado.';


CREATE TABLE veterinarios (
    nid_veterinario INT PRIMARY KEY AUTO_INCREMENT COMMENT 'identificador unico y autoincremental del veterinario.',
    snombre VARCHAR(50) NOT NULL COMMENT 'primer nombre del profesional.',
    sapellido VARCHAR(50) NOT NULL COMMENT 'apellido(s) del profesional.',  
    smatricula VARCHAR(20) NOT NULL UNIQUE COMMENT 'numero de matricula o licencia profesional. debe ser unico.',
    sespecialidad VARCHAR(50) NOT NULL COMMENT 'area de especializacion del veterinario (ej: oncologo, traumatologo).'
        
) COMMENT='tabla que registra la informacion de los veterinarios.';


CREATE TABLE historial_clinico (
    nid_historico INT PRIMARY KEY AUTO_INCREMENT COMMENT 'identificador unico y autoincremental del registro clinico.',
    nid_mascota INT NOT NULL COMMENT 'clave foranea que enlaza al registro con la mascota (tabla mascotas).',    
    nid_veterinario INT NOT NULL COMMENT 'clave foranea que enlaza al registro con el veterinario (tabla veterinarios).',
    dfecha_registro DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'fecha y hora del registro clinico. se establece automaticamente al insertar.',
    sdescripcion VARCHAR(250) NOT NULL COMMENT 'detalles del diagnostico, tratamiento o procedimiento realizado.',
    
    CONSTRAINT fk_historial_mascota
        FOREIGN KEY (nid_mascota)
        REFERENCES mascotas(nid_mascota)
        ON DELETE CASCADE
        ON UPDATE CASCADE,

    CONSTRAINT fk_historial_veterinario
        FOREIGN KEY (nid_veterinario)
        REFERENCES veterinarios(nid_veterinario)    
) COMMENT='almacena el registro detallado de las visitas y tratamientos de las mascotas.';

CREATE INDEX idx_mascotas_nid_dueno
ON mascotas (nid_dueno);

CREATE INDEX idx_historial_nid_mascota
ON historial_clinico (nid_mascota);

CREATE INDEX idx_historial_nid_veterinario
ON historial_clinico (nid_veterinario);
/*
3. SE REALIZAN LOS INSERT, LOS CAMPOS QUE SE AUTOINCREMENTAN NO SE AGREGAN
VALORES DEFAULT DE LAS TABLAS NO SON INVOCADOS (FECHA REGISTRO)
*/
INSERT INTO duenos (snombre, sapellido, stelefono, sdireccion)
VALUES ('JUAN','GONZALEZ', '11-23113454', 'AV LUXEMBURGO 101'),
       ('CARLOS','FERNANDEZ', '15-23893414', 'AV CALLAO 1234'),
       ('LAUTARO','LOPEZ', '15-21893432', 'AV DE LA CASTELLANA 12');

INSERT INTO mascotas (snombre, sespecie, dfecha_nacimiento, nid_dueno)
VALUES ('ROCCO','CANINO','2015-01-01',1),
       ('BONO','FELINO','2018-09-09',2),
       ('BAM BAM','REPTIL','2023-08-11',3);

INSERT INTO veterinarios (snombre, sapellido, smatricula, sespecialidad)
VALUES ('CAROLINA','RIVAS','VET-O7234','ONCOLOGO'),
       ('MARIA','PIRA','VET-T3412','TRAUMATOLOGO');


INSERT INTO historial_clinico (NID_MASCOTA,NID_VETERINARIO,SDESCRIPCION)
VALUES (1,1,'SE REVISA TUMOR BENIGNO EN PATA DELANTERA DERECHA, PENDIENTE DE EVOLUCION'),
       (3,2,'GOLPE CON SANGRADO A NIVEL DE LA NUCA, PENDIENTE DE EVOLUCION'),
       (2,1,'PRIMERA QUIMIO, PENDIENTE DE EVOLUCION');

/*
4. ACTUALIZACION DE VALORES
*/
UPDATE duenos
SET sdireccion = 'COLINAS 12'
WHERE nid_dueno = 3;

UPDATE veterinarios
SET sespecialidad = 'GINECOLOGO'
WHERE nid_veterinario = 1;

UPDATE historial_clinico
SET sdescripcion = 'EXAMEN DE RUTINA'
WHERE nid_historico = 2;

/*
5. ELIMINACION DE REGISTROS
*/

DELETE
FROM mascotas
WHERE nid_mascota = 2;

SELECT *
FROM historial_clinico
WHERE nid_mascota = 2

/*
6. CONSULTA JOIN SIMPLE
*/

SELECT m.snombre nombre_mascota,
       m.sespecie especie_mascota,
       CONCAT_WS(' ', d.snombre, d.sapellido) dueno_mascota
FROM duenos d
JOIN mascotas m ON d.nid_dueno = m.nid_dueno;

/*
7. CONSULTA JOIN MULTIPLE
*/

SELECT m.snombre nombre_mascota,
       m.sespecie especie_mascota,
       CONCAT_WS(' ', d.snombre, d.sapellido) dueno_mascota,
       CONCAT_WS(' ', v.snombre, v.sapellido) veterinario,
       hc.dfecha_registro,
       hc.sdescripcion
FROM duenos d
JOIN mascotas m ON d.nid_dueno = m.nid_dueno
JOIN historial_clinico hc ON m.nid_mascota = hc.nid_mascota
JOIN veterinarios v ON v.nid_veterinario = hc.nid_veterinario
ORDER BY 5 DESC;
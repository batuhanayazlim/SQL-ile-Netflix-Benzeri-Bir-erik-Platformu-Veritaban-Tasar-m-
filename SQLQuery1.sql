USE master
GO

IF EXISTS (SELECT * FROM sys.databases WHERE name = 'NetflixDBv4')
BEGIN
    ALTER DATABASE NetflixDBv4 SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE NetflixDBv4;
END
GO

CREATE DATABASE NetflixDBv4
GO

USE NetflixDBv4
GO
create table AbonelikPlanlari (
    PlanID int identity(1,1) primary key,
    PlanAdi varchar(50) not null unique,
    AylikUcret decimal(10,2) not null,
    Cozunurluk varchar(20) not null
)

create table Kullanicilar (
    KulID int identity(1,1) primary key,
    Mail varchar(100) unique not null,
    Sifre varchar(255) not null,
    UyelikTarihi datetime default getdate()
)

create table Abonelikler (
    AbonelikID int identity(1,1) primary key,
    KulID int not null,
    PlanID int not null,
    BaslangicTarihi datetime default getdate(),
    BitisTarihi datetime,
    AktifMi bit default 1,
    foreign key (KulID) references Kullanicilar(KulID) on delete cascade,
    foreign key (PlanID) references AbonelikPlanlari(PlanID) on delete cascade
)

create table Profiller (
    ProfilID int identity(1,1) primary key,
    KulID int not null,
    Isim varchar(50),
    Avatar varchar(255),
    foreign key (KulID) references Kullanicilar(KulID) on delete cascade
)

create table Yonetmenler (
    YonetmenID int identity(1,1) primary key,
    AdSoyad varchar(100) not null,
    Ulke varchar(50)
)

create table Kategoriler (
    KategoriID int identity(1,1) primary key,
    KategoriAdi varchar(50) unique not null
)

create table Filmler (
    FilmID int identity(1,1) primary key,
    YonetmenID int not null,
    Baslik varchar(200) not null,
    Aciklama varchar(max),
    YayinYili int,
    SureDk int,
    AktifMi bit default 1, 
    EklemeTarihi datetime default getdate(),
    foreign key (YonetmenID) references Yonetmenler(YonetmenID) on delete cascade
)

create table Diziler (
    DiziID int identity(1,1) primary key,
    YonetmenID int not null,
    Baslik varchar(200) not null,
    Aciklama varchar(max),
    BaslangicYili int,
    BittiMi bit default 0,
    AktifMi bit default 1,
    EklemeTarihi datetime default getdate(),
    foreign key (YonetmenID) references Yonetmenler(YonetmenID) on delete cascade
)

create table DiziBolumleri (
    BolumID int identity(1,1) primary key,
    DiziID int not null,
    SezonNo int not null,
    BolumNo int not null,
    BolumAdi varchar(150),
    SureDk int not null,
    YayinTarihi date,
    foreign key (DiziID) references Diziler(DiziID) on delete cascade,
    UNIQUE (DiziID, SezonNo, BolumNo)
)

create table FilmKategorileri (
    FilmID int not null,
    KategoriID int not null,
    primary key (FilmID, KategoriID),
    foreign key (FilmID) references Filmler(FilmID) on delete cascade,
    foreign key (KategoriID) references Kategoriler(KategoriID) on delete cascade
)
create table DiziKategorileri (
    DiziID int not null,
    KategoriID int not null,
    primary key (DiziID, KategoriID),
    foreign key (DiziID) references Diziler(DiziID) on delete cascade,
    foreign key (KategoriID) references Kategoriler(KategoriID) on delete cascade
)

create table IzlemeGecmisi (
    GecmisID int identity(1,1) primary key,
    ProfilID int not null,
    FilmID int null,
    BolumID int null,
    IzlemeTarihi datetime default getdate(),
    foreign key (ProfilID) references Profiller(ProfilID) on delete cascade,
    foreign key (FilmID) references Filmler(FilmID), 
    foreign key (BolumID) references DiziBolumleri(BolumID)
)

create table Favoriler (
    FavoriID int identity(1,1) primary key,
    ProfilID int not null,
    FilmID int null,
    DiziID int null,
    EklemeTarihi datetime default getdate(),
    foreign key (ProfilID) references Profiller(ProfilID) on delete cascade,
    foreign key (FilmID) references Filmler(FilmID),
    foreign key (DiziID) references Diziler(DiziID)
)
GO
insert into AbonelikPlanlari (PlanAdi, AylikUcret, Cozunurluk) values
('Temel', 69.99, '720p'), ('Standart', 109.99, '1080p'), ('Premium', 149.99, '4K')

insert into Kullanicilar (Mail, Sifre) values
('ahmet@mail.com','1234'),
('mehmet@mail.com','abcd'),
('ayse@mail.com','xyzt'),
('fatma@mail.com','5678'),
('ali@mail.com','klmn')

insert into Abonelikler (KulID, PlanID, BitisTarihi) values
(1,1, DATEADD(M,1,GETDATE())),
(2,2, DATEADD(M,1,GETDATE())),
(3,3, DATEADD(M,1,GETDATE())),
(4,1, DATEADD(M,1,GETDATE())),
(5,2, DATEADD(M,1,GETDATE()))

insert into Profiller (KulID, Isim, Avatar) values
(1, 'Ahmet', 'img1.png'),
(1, 'Ahmet Cocuk', 'kid.png'),
(1, 'Ahmet Ofis', 'office.png'),
(2, 'Mehmet', 'img2.png'),
(2, 'Mehmet Eþi', 'img2b.png'),
(3, 'Ayse', 'img3.png'),
(4, 'Fatma', 'img4.png'),
(5, 'Ali', 'img5.png')

insert into Yonetmenler (AdSoyad, Ulke) values
('Christopher Nolan', 'ABD'),
('Vince Gilligan', 'ABD'),
('David Fincher', 'ABD'),
('Baran bo Odar', 'Almanya'),
('Nuri Bilge Ceylan', 'Türkiye')

insert into Kategoriler (KategoriAdi) values 
('Bilim Kurgu'), ('Dram'), ('Gerilim'), ('Aksiyon'), ('Suç')

-- Filmler 
insert into Filmler (YonetmenID, Baslik, SureDk, YayinYili, AktifMi) values
(1, 'Inception', 148, 2010, 1),
(3, 'Fight Club', 139, 1999, 1),
(5, 'Kýþ Uykusu', 196, 2014, 1),
(1, 'Interstellar', 169, 2014, 1),
(3, 'Seven', 127, 1995, 1),
(1, 'Silent Paradox', 92, 2012, 1),
(1, 'Last Equation', 88, 2008, 0), 
(2, 'Cold Signal', 85, 2011, 1),
(2, 'Hidden Choice', 90, 2014, 1),
(3, 'Dark Evidence', 89, 2006, 1),
(3, 'Final Pattern', 94, 2009, 1);

insert into Diziler (YonetmenID, Baslik, BaslangicYili) values
(2, 'Breaking Bad', 2008),
(4, 'Dark', 2017),
(3, 'Mindhunter', 2017),
(2, 'Better Call Saul', 2015),
(1, 'Westworld', 2016)

insert into DiziBolumleri (DiziID, SezonNo, BolumNo, BolumAdi, SureDk) values
(1, 1, 1, 'Pilot', 58), 
(1, 1, 2, 'Cat in the Bag', 48),
(1, 2, 1, 'Seven Thirty-Seven', 47),
(2, 1, 1, 'Secrets', 51),
(2, 1, 2, 'Lies', 50)

insert into FilmKategorileri (FilmID, KategoriID) values 
(1,1), (2,2), (3,2), (4,1), (5,5),
(6,1), (7,1), (8,3), (9,2), (10,1), (11,1);

insert into DiziKategorileri (DiziID, KategoriID) values 
(1,5), (2,1), (3,5), (4,5), (5,1)

insert into IzlemeGecmisi (ProfilID, FilmID, BolumID) values
(1, 1, NULL), (2, NULL, 1), (3, 3, NULL), (4, NULL, 4), (1, NULL, 2),
(2, 6, NULL), (1, 11, NULL), (1, 7, NULL)

insert into Favoriler (ProfilID, FilmID, DiziID) values
(1, 1, NULL), (2, NULL, 1), (3, 2, NULL), (4, NULL, 2), (5, 5, NULL)
GO

	SELECT 
		P.Isim AS ProfilAdi,
		F.Baslik AS FilmAdi,
		G.IzlemeTarihi
	FROM IzlemeGecmisi G
	JOIN Profiller P ON G.ProfilID = P.ProfilID
	JOIN Filmler F ON G.FilmID = F.FilmID;

	SELECT Baslik, YayinYili, YonetmenID
	FROM Filmler 
	WHERE YonetmenID IN (
		SELECT YonetmenID 
		FROM Yonetmenler 
		WHERE Ulke = 'ABD'
	);

	SELECT Baslik, SureDk
	FROM Filmler 
	WHERE AktifMi = 1 AND Baslik LIKE '%a%';

	SELECT 
		Baslik,
		SureDk,
		CASE 
			WHEN SureDk < 100 THEN 'Kýsa Film'
			ELSE 'Uzun Film'
		END AS SureTipi
	FROM Filmler
	WHERE AktifMi = 1;

	SELECT 
		Y.AdSoyad, 
		COUNT(F.FilmID) as FilmSayisi
	FROM Yonetmenler Y
	JOIN Filmler F ON Y.YonetmenID = F.YonetmenID
	WHERE F.AktifMi = 1
	GROUP BY Y.AdSoyad
	ORDER BY FilmSayisi DESC;
	GO